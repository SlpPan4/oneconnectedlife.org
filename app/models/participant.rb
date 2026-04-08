# == Schema Information
#
# Table name: participants
#
#  id                     :integer          not null, primary key
#  email                  :string
#  name                   :string           not null
#  phone                  :string
#  status                 :string           default("drop_in"), not null
#  working_on             :text
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  hipsy_order_id         :string
#  ticket_tailor_order_id :string
#  user_id                :integer
#
# Indexes
#
#  index_participants_on_email    (email)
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
  has_many :attendances, dependent: :destroy
  has_many :event_sessions, through: :attendances
  has_many :reflections, dependent: :destroy
  has_many :game_plays, dependent: :destroy
  has_many :games_played, through: :game_plays, source: :connection_game

  validates :name, presence: true, uniqueness: true

  scope :ordered, -> { order(:name) }
  scope :drop_in, -> { where(status: "drop_in") }
  scope :committed, -> { where(status: "committed") }

  def committed?
    status == "committed"
  end

  def coach
    user&.coach
  end

  def anonymize!
    user&.reflections&.destroy_all
    reflections.destroy_all
    update!(
      name: "Deleted Participant ##{id}",
      email: nil,
      phone: nil,
      working_on: nil,
      status: "inactive",
      user: nil
    )
  end
end
