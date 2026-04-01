# == Schema Information
#
# Table name: attendances
#
#  id               :integer          not null, primary key
#  attended         :boolean          default(FALSE)
#  rsvp             :string           default("yes")
#  source           :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  event_session_id :integer          not null
#  participant_id   :integer          not null
#
# Indexes
#
#  index_attendances_on_event_session_id                     (event_session_id)
#  index_attendances_on_participant_id                       (participant_id)
#  index_attendances_on_participant_id_and_event_session_id  (participant_id,event_session_id) UNIQUE
#
# Foreign Keys
#
#  event_session_id  (event_session_id => event_sessions.id)
#  participant_id    (participant_id => participants.id)
#
class Attendance < ApplicationRecord
  RSVP_STATES = %w[yes maybe no].freeze
  NEXT_RSVP = { nil => "yes", "yes" => "maybe", "maybe" => "no", "no" => "yes" }.freeze

  belongs_to :participant
  belongs_to :event_session

  validates :rsvp, inclusion: { in: RSVP_STATES }, allow_nil: true

  scope :attended, -> { where(attended: true) }
  scope :rsvped, -> { where(rsvp: "yes") }
  scope :from_ticket_tailor, -> { where(source: "ticket_tailor") }
  scope :from_hipsy, -> { where(source: "hipsy") }

  def cycle_rsvp!
    update!(rsvp: NEXT_RSVP[rsvp])
  end
end
