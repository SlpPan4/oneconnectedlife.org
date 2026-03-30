class Reflection < ApplicationRecord
  belongs_to :participant
  belongs_to :event_session, optional: true

  validates :content, presence: true

  scope :by_participant, -> { where(author_type: "participant") }
  scope :by_coach, -> { where(author_type: "coach") }
  scope :recent, -> { order(submitted_at: :desc) }

  before_create { self.submitted_at ||= Time.current }
end
