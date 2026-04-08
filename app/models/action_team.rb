class ActionTeam < ApplicationRecord
  # Tailwind color tokens available for team color-coding.
  # Mirrors the convention used in ModuleDefinition.
  COLORS = %w[
    red-500
    orange-500
    amber-500
    yellow-500
    lime-500
    green-500
    emerald-500
    teal-500
    cyan-500
    sky-500
    blue-500
    indigo-500
    violet-500
    purple-500
    fuchsia-500
    pink-500
    rose-500
    slate-500
  ].freeze

  belongs_to :user
  has_many :aktions, foreign_key: :action_team_id, dependent: :nullify
  has_many :verbs, foreign_key: :action_team_id, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :color, presence: true, inclusion: { in: COLORS }

  scope :ordered, -> { order(:position, :name) }

  # Apply this team to all aktions whose verb belongs to this team.
  # By default, only fills aktions with no team set; pass force: true to overwrite.
  def retag_past_aktions!(force: false)
    verb_ids = verbs.pluck(:id)
    return 0 if verb_ids.empty?

    scope = user.aktions.where(verb_id: verb_ids)
    scope = scope.where(action_team_id: nil) unless force
    scope.update_all(action_team_id: id, updated_at: Time.current)
  end
end
