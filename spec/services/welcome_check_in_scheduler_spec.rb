require "rails_helper"

RSpec.describe WelcomeCheckInScheduler do
  let(:user) { create(:user, phone_number: "+31612345678", timezone: "UTC") }
  let(:partner) { create(:user, phone_number: "+31687654321") }
  let!(:profile) { create(:welcome_profile, user: user, check_ins_per_day: 3, active: true) }
  let!(:partnership) { create(:welcome_partnership, :active, user: user, partner: partner) }

  subject { described_class.new(user) }

  describe "#due?" do
    context "during waking hours with no check-ins today" do
      # Travel to the very end of the waking window so every random schedule
      # pick is guaranteed to be in the past (otherwise this test is flaky on
      # the deterministic-random seed derived from user.id).
      it "returns true" do
        travel_to Time.zone.parse("21:00") do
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

  describe "#seed_for_today (regression: must be process-stable)" do
    # Ruby's String#hash is salted with a per-process random seed, so using it
    # for seeding silently changes the "deterministic" schedule on every Puma
    # restart. Pin the seed to a SHA256-derived integer that is identical
    # across processes, deploys, and container restarts.
    it "returns a fixed SHA256-derived integer for a known date + user_id" do
      pinned_user = build_stubbed(:user, id: 42)
      pinned_scheduler = described_class.new(pinned_user)
      expected = Digest::SHA256.hexdigest("2026-04-08-42").to_i(16)

      travel_to Time.zone.parse("2026-04-08 12:00") do
        expect(pinned_scheduler.send(:seed_for_today)).to eq(expected)
      end
    end
  end

  describe "#todays_slots" do
    it "returns one slot per scheduled check-in for the day" do
      travel_to Time.zone.parse("08:00") do
        slots = subject.todays_slots
        expect(slots.length).to eq(profile.check_ins_per_day)
      end
    end

    it "returns a 10-minute bucket within the waking window for each slot" do
      travel_to Time.zone.parse("08:00") do
        subject.todays_slots.each do |slot|
          expect(slot[:bucket_end_minute] - slot[:bucket_start_minute]).to eq(10)
          expect(slot[:bucket_start_minute] % 10).to eq(0)
          expect(slot[:bucket_start_minute]).to be >= profile.waking_start_hour * 60
          expect(slot[:bucket_end_minute]).to be <= profile.waking_end_hour * 60
          expect(slot[:sent_at]).to be_nil
        end
      end
    end

    it "matches sent check-ins positionally and exposes their actual sent_at" do
      travel_to Time.zone.parse("08:00") do
        first_sent = create(:welcome_check_in, user: user, sent_at: Time.current)
        slots = subject.todays_slots
        expect(slots.first[:sent_at]).to be_within(1.second).of(first_sent.sent_at)
        expect(slots.drop(1).map { |s| s[:sent_at] }).to all(be_nil)
      end
    end
  end

  describe "timezone-independence (#161)" do
    # The scheduler must produce the same result regardless of the ambient
    # Time.zone of the caller. The recurring job runs with Time.zone = UTC by
    # default, while the dashboard runs with Time.zone = user.timezone. Both
    # must agree on what date it is for the user — especially across the day
    # boundary in user-local time.
    let(:tokyo_user) { create(:user, phone_number: "+819012345678", timezone: "Asia/Tokyo") }
    let!(:tokyo_profile) { create(:welcome_profile, user: tokyo_user, check_ins_per_day: 3, active: true) }
    let!(:tokyo_partnership) { create(:welcome_partnership, :active, user: tokyo_user, partner: partner) }

    subject { described_class.new(tokyo_user) }

    it "uses the user's local date for seeding regardless of caller Time.zone" do
      # 23:30 UTC == 08:30 next day in Tokyo. Server (UTC) thinks "today" but
      # the user is already in "tomorrow".
      travel_to Time.utc(2026, 4, 7, 23, 30) do
        utc_buckets = nil
        Time.use_zone("UTC") { utc_buckets = subject.todays_slots.map { |s| s[:bucket_start_minute] } }

        tokyo_buckets = nil
        Time.use_zone("Asia/Tokyo") { tokyo_buckets = subject.todays_slots.map { |s| s[:bucket_start_minute] } }

        expect(utc_buckets).to eq(tokyo_buckets),
          "scheduler should produce identical slots regardless of caller Time.zone"
      end
    end
  end
end
