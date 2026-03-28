require "rails_helper"

RSpec.describe DeadlineReminderJob, type: :job do
  let(:performer) { create(:user) }
  let(:customer) { create(:user) }

  it "marks promises due within 2 hours as reminded" do
    promise = create(:promise, :active, performer: performer, customer: customer, deadline: 1.hour.from_now)
    described_class.perform_now
    expect(promise.reload.deadline_reminded_at).to be_present
  end

  it "does not remind promises due more than 2 hours out" do
    promise = create(:promise, :active, performer: performer, customer: customer, deadline: 3.hours.from_now)
    described_class.perform_now
    expect(promise.reload.deadline_reminded_at).to be_nil
  end

  it "does not re-remind already reminded promises" do
    promise = create(:promise, :active, performer: performer, customer: customer, deadline: 1.hour.from_now, deadline_reminded_at: 30.minutes.ago)
    described_class.perform_now
    expect(promise.reload.deadline_reminded_at).to be_within(1.second).of(30.minutes.ago)
  end

  it "does not remind non-active promises" do
    promise = create(:promise, :fulfilled_pending, performer: performer, customer: customer, deadline: 1.hour.from_now)
    described_class.perform_now
    expect(promise.reload.deadline_reminded_at).to be_nil
  end
end
