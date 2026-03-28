class NotificationsController < ApplicationController
  def index
    @notifications = Current.user.notifications.order(created_at: :desc).limit(50)
  end

  def update
    notification = Current.user.notifications.find(params[:id])
    notification.mark_read!
    redirect_to notification.promise ? promise_path(notification.promise) : notifications_path
  end

  def mark_all_read
    Current.user.notifications.unread.update_all(read_at: Time.current)
    redirect_to notifications_path, notice: "All notifications marked as read."
  end
end
