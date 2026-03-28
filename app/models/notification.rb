# == Schema Information
#
# Table name: notifications
#
#  id                :integer          not null, primary key
#  body              :text             not null
#  notification_type :string           not null
#  read_at           :datetime
#  title             :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  promise_id        :integer
#  user_id           :integer          not null
#
# Indexes
#
#  index_notifications_on_promise_id              (promise_id)
#  index_notifications_on_user_id                 (user_id)
#  index_notifications_on_user_id_and_created_at  (user_id,created_at)
#  index_notifications_on_user_id_and_read_at     (user_id,read_at)
#
# Foreign Keys
#
#  promise_id  (promise_id => promises.id)
#  user_id     (user_id => users.id)
#
class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :promise, optional: true

  validates :notification_type, :title, :body, presence: true

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(created_at: :desc).limit(20) }

  after_create_commit :broadcast_to_user

  def read?
    read_at.present?
  end

  def mark_read!
    update!(read_at: Time.current) unless read?
  end

  private

  def broadcast_to_user
    broadcast_prepend_to "notifications_user_#{user_id}",
      target: "notifications",
      partial: "notifications/notification",
      locals: { notification: self }
  end
end
