require "rails_helper"

RSpec.describe WelcomeCheckInScheduler do
  let(:user) { create(:user, phone_number: "+31612345678", timezone: "UTC") }
  let(:partner) { create(:user, phone_number: "+31687654321") }
  let!(:profile) { create(:welcome_profile, user: user, check_ins_per_day: 3, active: true) }
  let!(:partnership) { create(:welcome_partnership, :active, user: user, partner: partner) }

  subject { described_class.new(user) }

  describe "#due?" do
    context "during waking hours with no check-ins today" do
      it "returns true" do
        travel_to Time.zone.parse("12:00") do
          expect(subject.due?).to be true
        end
      end
    end

    context "during quiet hours" do
      it "returns false" do
        travel_to Time.zone.parse("23:30") do
          expect(subject.due?).to be false
        end
      end
    end

    context "when profile is inactive" do
      before { profile.update!(active: false) }

      it "returns false" do
        travel_to Time.zone.parse("12:00") do
          expect(subject.due?).to be false
        end
      end
    end

    context "when no partnership" do
      before { partnership.end_partnership! }

      it "returns false" do
        travel_to Time.zone.parse("12:00") do
          expect(subject.due?).to be false
        end
      end
    end

    context "when all check-ins for today are sent" do
      before do
        3.times { create(:welcome_check_in, user: user, sent_at: Time.current) }
      end

      it "returns false" do
        travel_to Time.zone.parse("12:00") do
          expect(subject.due?).to be false
        end
      end
    end

    context "when user has no phone number" do
      before { user.update!(phone_number: nil) }

      it "returns false" do
        travel_to Time.zone.parse("12:00") do
          expect(subject.due?).to be false
        end
      end
    end
  end

  describe "#upcoming_times" do
    # WelcomeCheckInJob runs at :00 and :30 of each hour (cron 0,30 * * * *).
    # The displayed upcoming times must match when delivery will actually happen,
    # so each scheduled minute is rounded UP to the next :00 or :30 boundary.
    it "rounds each scheduled time up to the next :00 or :30 boundary" do
      travel_to Time.zone.parse("08:00") do
        times = subject.upcoming_times
        expect(times).not_to be_empty
        times.each do |t|
          expect(t.min).to satisfy("be 0 or 30, got #{t.min}") { |m| m == 0 || m == 30 }
          expect(t.sec).to eq(0)
        end
      end
    end

    it "returns times that are not in the past" do
      travel_to Time.zone.parse("12:00") do
        subject.upcoming_times.each do |t|
          expect(t).to be >= Time.current
        end
      end
    end
  end
end
