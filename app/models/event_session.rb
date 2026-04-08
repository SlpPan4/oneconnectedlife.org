# == Schema Information
#
# Table name: event_sessions
#
#  id                     :integer          not null, primary key
#  ends_at                :datetime
#  location               :string
#  starts_at              :datetime         not null
#  status                 :string           default("scheduled")
#  title                  :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  event_id               :integer          not null
#  hipsy_event_id         :string
#  ticket_tailor_event_id :string
#
# Indexes
#
#  index_event_sessions_on_event_id  (event_id)
#
# Foreign Keys
#
#  event_id  (event_id => events.id)
#
class EventSession < ApplicationRecord
  belongs_to :event
  has_many :attendances, dependent: :destroy
  has_many :participants, through: :attendances
  has_many :reflections, as: :reflectable, dependent: :destroy

  validates :starts_at, presence: true

  scope :upcoming, -> { where("starts_at > ?", Time.current).order(:starts_at) }
  scope :past, -> { where("starts_at < ?", Time.current).order(starts_at: :desc) }
  scope :scheduled, -> { where(status: "scheduled") }

  def display_title
    title.presence || event.title
  end

  def display_location
    location.presence || event.location
  end

  def on_ticket_tailor?
    ticket_tailor_event_id.present?
  end

  def on_hipsy?
    hipsy_event_id.present?
  end
end
