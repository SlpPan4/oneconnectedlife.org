require "rails_helper"

RSpec.describe "Notifications", type: :request do
  let(:user) { create(:user) }
  let(:promise) { create(:promise, performer: user) }

  before { sign_in_as(user) }

  describe "GET /notifications" do
    it "lists notifications" do
      create(:notification, user: user, promise: promise)
      get notifications_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New promise")
    end
  end

  describe "PATCH /notifications/:id" do
    it "marks notification as read and redirects to promise" do
      notification = create(:notification, user: user, promise: promise)
      patch notification_path(notification)
      expect(notification.reload.read_at).to be_present
      expect(response).to redirect_to(promise_path(promise))
    end
  end

  describe "PATCH /notifications/mark_all_read" do
    it "marks all as read" do
      create_list(:notification, 3, user: user, promise: promise)
      patch mark_all_read_notifications_path
      expect(user.notifications.unread.count).to eq(0)
    end
  end
end
