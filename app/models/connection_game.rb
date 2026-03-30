# == Schema Information
#
# Table name: connection_games
#
#  id               :integer          not null, primary key
#  active           :boolean          default(TRUE), not null
#  aliases          :text
#  complexity       :string
#  connection_level :string
#  description      :text
#  domain           :string
#  group_size_max   :integer
#  group_size_min   :integer
#  haiku            :text
#  importance       :string
#  intensity        :string
#  name             :string           not null
#  online           :boolean          default(FALSE), not null
#  position         :integer
#  rules            :text
#  stewards         :string
#  why_we_play      :text
#  wild_card        :boolean          default(FALSE), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  coda_row_id      :string
#
# Indexes
#
#  index_connection_games_on_name  (name) UNIQUE
#
class ConnectionGame < ApplicationRecord
  CONNECTION_LEVELS = %w[source self other group world].freeze
  INTENSITIES = %w[mild medium spicy hot].freeze
  DOMAINS = %w[personal interpersonal transpersonal].freeze
  COMPLEXITIES = %w[simple medium complex very_complex].freeze
  IMPORTANCES = %w[foundational core important good optional].freeze

  validates :name, presence: true, uniqueness: true
  validates :connection_level, inclusion: { in: CONNECTION_LEVELS }, allow_nil: true
  validates :intensity, inclusion: { in: INTENSITIES }, allow_nil: true
  validates :domain, inclusion: { in: DOMAINS }, allow_nil: true
  validates :complexity, inclusion: { in: COMPLEXITIES }, allow_nil: true
  validates :importance, inclusion: { in: IMPORTANCES }, allow_nil: true

  has_many :game_plays, dependent: :destroy
  has_many :participants, through: :game_plays

  scope :active, -> { where(active: true) }
  scope :by_connection_level, ->(level) { where(connection_level: level) }
  scope :by_intensity, ->(intensity) { where(intensity: intensity) }
  scope :ordered, -> { order(:position, :name) }
end
