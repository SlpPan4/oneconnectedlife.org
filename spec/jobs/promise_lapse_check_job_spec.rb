require "rails_helper"

RSpec.describe PromiseLapseCheckJob, type: :job do
  let(:performer) { create(:user) }
  let(:customer) { create(:user) }

  def create_overdue_promise(**traits_and_attrs)
    promise = create(:promise, **traits_and_attrs, deadline: 1.day.from_now)
    promise.update_column(:deadline, 1.hour.ago)
    promise
  end

  it "lapses overdue active promises" do
    promise = create_overdue_promise(status: "in_progress", performer: performer, customer: customer)
    described_class.perform_now
    expect(promise.reload.status).to eq("lapsed")
  end

  it "does not lapse fulfilled_pending promises (handled by ConfirmationOverdueCheckJob)" do
    promise = create_overdue_promise(status: "fulfilled_pending", performer: performer, customer: customer)
    described_class.perform_now
    expect(promise.reload.status).to eq("fulfilled_pending")
  end

  it "does not lapse promises with future deadlines" do
    promise = create(:promise, :active, performer: performer, customer: customer, deadline: 1.day.from_now)
    described_class.perform_now
    expect(promise.reload.status).to eq("in_progress")
  end

  it "does not lapse already terminal promises" do
    promise = create_overdue_promise(status: "satisfied", performer: performer, customer: customer)
    described_class.perform_now
    expect(promise.reload.status).to eq("satisfied")
  end
end
