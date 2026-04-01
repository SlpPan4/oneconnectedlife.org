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
#  module_key              :string           default("connection_games"), not null
#  status                  :string           default("draft")
#  timezone                :string
#  title                   :string           not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  ticket_tailor_series_id :string
#
class Event < ApplicationRecord
  has_one_attached :image
  has_many :event_sessions, dependent: :destroy

  validates :title, presence: true
  validates :module_key, presence: true

  scope :upcoming, -> { joins(:event_sessions).where("event_sessions.starts_at > ?", Time.current).distinct }
  scope :past, -> { joins(:event_sessions).where("event_sessions.starts_at < ?", Time.current).distinct }
  scope :published, -> { where(status: "published") }
  scope :draft, -> { where(status: "draft") }
  scope :for_module, ->(key) { where(module_key: key) }

  def on_ticket_tailor?
    ticket_tailor_series_id.present?
  end

  def on_hipsy?
    hipsy_event_slug.present?
  end

  def next_session
    event_sessions.where("starts_at > ?", Time.current).order(:starts_at).first
  end

  def next_sessions(limit = 3)
    event_sessions.where("starts_at > ?", Time.current).order(:starts_at).limit(limit)
  end

  def module_name
    ModuleDefinition.find(module_key).name rescue module_key.titleize
  end

  def branded_title
    "#{title} by One Connected Life"
  end
end
