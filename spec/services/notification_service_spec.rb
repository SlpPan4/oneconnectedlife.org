require "rails_helper"

RSpec.describe NotificationService do
  let(:performer) { create(:user) }
  let(:customer) { create(:user) }
  let(:bot) { create(:user, :bot) }

  describe ".promise_offered" do
    it "notifies the customer" do
      promise = create(:promise, performer: performer, customer: customer)
      expect { NotificationService.promise_offered(promise) }.to change(Notification, :count).by(1)
      expect(Notification.last.user).to eq(customer)
    end

    it "skips bot customers" do
      promise = create(:promise, performer: performer, customer: bot)
      expect { NotificationService.promise_offered(promise) }.not_to change(Notification, :count)
    end
  end

  describe ".promise_accepted" do
    it "notifies the performer" do
      promise = create(:promise, :active, performer: performer, customer: customer)
      expect { NotificationService.promise_accepted(promise) }.to change(Notification, :count).by(1)
      expect(Notification.last.user).to eq(performer)
    end
  end

  describe ".fulfillment_reported" do
    it "notifies the customer" do
      promise = create(:promise, :fulfilled_pending, performer: performer, customer: customer)
      expect { NotificationService.fulfillment_reported(promise) }.to change(Notification, :count).by(1)
      expect(Notification.last.user).to eq(customer)
    end

    it "skips bot customers" do
      promise = create(:promise, :fulfilled_pending, performer: performer, customer: bot)
      expect { NotificationService.fulfillment_reported(promise) }.not_to change(Notification, :count)
    end
  end

  describe ".promise_lapsed" do
    it "notifies both non-bot parties" do
      promise = create(:promise, :lapsed, performer: performer, customer: customer)
      expect { NotificationService.promise_lapsed(promise) }.to change(Notification, :count).by(2)
    end

    it "skips bot in notifications" do
      promise = create(:promise, :lapsed, performer: performer, customer: bot)
      expect { NotificationService.promise_lapsed(promise) }.to change(Notification, :count).by(1)
      expect(Notification.last.user).to eq(performer)
    end
  end
end
