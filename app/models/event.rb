# == Schema Information
#
# Table name: events
#
#  id                      :integer          not null, primary key
#  description             :text
#  event_type              :string           default("standalone")
#  hipsy_event_slug        :string
#  image_url               :string
#  location                :string
#  status                  :string           default("draft")
#  timezone                :string
#  title                   :string           not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  ticket_tailor_series_id :string
#
class Event < ApplicationRecord
  has_many :event_sessions, dependent: :destroy

  validates :title, presence: true

  scope :upcoming, -> { joins(:event_sessions).where("event_sessions.starts_at > ?", Time.current).distinct }
  scope :past, -> { joins(:event_sessions).where("event_sessions.starts_at < ?", Time.current).distinct }
  scope :published, -> { where(status: "published") }
  scope :draft, -> { where(status: "draft") }

  def on_ticket_tailor?
    ticket_tailor_series_id.present?
  end

  def on_hipsy?
    hipsy_event_slug.present?
  end

  def next_session
    event_sessions.where("starts_at > ?", Time.current).order(:starts_at).first
  end
end
