class Attendance < ApplicationRecord
  belongs_to :participant
  belongs_to :event_session

  scope :attended, -> { where(attended: true) }
  scope :from_ticket_tailor, -> { where(source: "ticket_tailor") }
  scope :from_hipsy, -> { where(source: "hipsy") }
end
