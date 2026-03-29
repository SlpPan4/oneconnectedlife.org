# == Schema Information
#
# Table name: participants
#
#  id         :integer          not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
# Indexes
#
#  index_participants_on_name     (name) UNIQUE
#  index_participants_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class Participant < ApplicationRecord
  belongs_to :user, optional: true
  has_many :video_participants, dependent: :destroy
  has_many :videos, through: :video_participants

  validates :name, presence: true, uniqueness: true

  scope :ordered, -> { order(:name) }
end
