# == Schema Information
#
# Table name: friendships
#
#  id               :integer          not null, primary key
#  friend_name      :string           not null
#  friend_phone     :string           not null
#  last_check_in_at :datetime
#  status           :string           default("pending"), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  user_id          :integer          not null
#
# Indexes
#
#  index_friendships_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class Friendship < ApplicationRecord
  belongs_to :user

  STATUSES = %w[pending active declined].freeze

  validates :friend_name, presence: true
  validates :friend_phone, presence: true,
            format: { with: /\A\+\d{10,15}\z/, message: "must be in international format (e.g., +31612345678)" }
  validates :status, presence: true, inclusion: { in: STATUSES }

  scope :active, -> { where(status: "active") }
  scope :pending, -> { where(status: "pending") }

  normalizes :friend_phone, with: ->(p) { p&.gsub(/\s/, "")&.presence }
end
