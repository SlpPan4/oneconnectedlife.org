# == Schema Information
#
# Table name: welcome_strategies
#
#  id           :integer          not null, primary key
#  category     :string           not null
#  custom_text  :string
#  position     :integer          default(0), not null
#  strategy_key :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#
# Indexes
#
#  index_welcome_strategies_on_user_id                   (user_id)
#  index_welcome_strategies_on_user_id_and_strategy_key  (user_id,strategy_key) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class WelcomeStrategy < ApplicationRecord
  belongs_to :user

  CATEGORIES = %w[solo reach_out].freeze

  CATALOG = {
    solo: [
      { key: "meditation", label: "Meditation" },
      { key: "byron_katie", label: "Byron Katie inquiry" },
      { key: "journaling", label: "Journaling" },
      { key: "body_scan", label: "Body scan" },
      { key: "breathing", label: "Breathing exercise" },
      { key: "cold_shower", label: "Cold shower" },
      { key: "walk", label: "Go for a walk" },
      { key: "stretching", label: "Stretching" },
      { key: "music", label: "Listen to music" },
      { key: "eft_tapping", label: "EFT tapping" }
    ],
    reach_out: [
      { key: "call_partner", label: "Call your partner" },
      { key: "text_partner", label: "Text your partner" },
      { key: "call_friend", label: "Call a friend" },
      { key: "support_group", label: "Reach out to a support group" },
      { key: "therapy", label: "Contact your therapist" },
      { key: "ask_hug", label: "Ask someone for a hug" },
      { key: "share_someone", label: "Share with someone you trust" }
    ]
  }.freeze

  validates :strategy_key, presence: true
  validates :category, inclusion: { in: CATEGORIES }

  scope :solo, -> { where(category: "solo") }
  scope :reach_out, -> { where(category: "reach_out") }
  scope :ordered, -> { order(:position) }

  def label
    entry = CATALOG.values.flatten.find { |s| s[:key] == strategy_key }
    entry ? entry[:label] : custom_text.presence || strategy_key.humanize
  end

  def custom?
    CATALOG.values.flatten.none? { |s| s[:key] == strategy_key }
  end
end
