require "rails_helper"

RSpec.describe ConfirmationOverdueCheckJob, type: :job do
  let(:performer) { create(:user) }
  let(:customer) { create(:user) }
  let!(:relationship) { create(:customer_relationship, customer: customer, performer: performer) }

  def create_overdue_fulfilled_promise
    promise = create(:promise, :fulfilled_pending, performer: performer, customer: customer, deadline: 1.day.from_now)
    promise.update_column(:deadline, 1.hour.ago)
    promise
  end

  it "lapses overdue fulfilled_pending promises" do
    promise = create_overdue_fulfilled_promise
    described_class.perform_now
    expect(promise.reload.status).to eq("lapsed")
  end

  it "records missed confirmation" do
    create_overdue_fulfilled_promise
    described_class.perform_now
    expect(relationship.reload.missed_confirmations).to eq(1)
  end

  it "sends notifications" do
    create_overdue_fulfilled_promise
    expect { described_class.perform_now }.to change(Notification, :count).by_at_least(1)
  end

  it "skips bot customers" do
    bot = create(:user, :bot)
    promise = create(:promise, :fulfilled_pending, performer: performer, customer: bot, deadline: 1.day.from_now)
    promise.update_column(:deadline, 1.hour.ago)
    # Bot promise should not be processed by this job (lapse check handles it)
    described_class.perform_now
    expect(promise.reload.status).to eq("fulfilled_pending")
  end
end
