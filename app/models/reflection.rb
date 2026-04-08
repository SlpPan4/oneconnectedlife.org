# == Schema Information
#
# Table name: reflections
#
#  id               :integer          not null, primary key
#  author_type      :string           default("participant"), not null
#  content          :text             not null
#  reflectable_type :string
#  submitted_at     :datetime
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  event_session_id :integer
#  participant_id   :integer
#  reflectable_id   :integer
#  user_id          :integer          not null
#
# Indexes
#
#  index_reflections_on_event_session_id  (event_session_id)
#  index_reflections_on_participant_id    (participant_id)
#  index_reflections_on_reflectable       (reflectable_type,reflectable_id)
#  index_reflections_on_user_id           (user_id)
#
# Foreign Keys
#
#  event_session_id  (event_session_id => event_sessions.id)
#  participant_id    (participant_id => participants.id)
#  user_id           (user_id => users.id)
#
class Reflection < ApplicationRecord
  REFLECTABLE_TYPES = %w[EventSession GamePlay Video WelcomeCheckIn].freeze

  belongs_to :user
  belongs_to :participant, optional: true
  belongs_to :reflectable, polymorphic: true, optional: true
  belongs_to :event_session, optional: true # DEPRECATED — use reflectable
  has_many :comments, as: :commentable, dependent: :destroy

  validates :content, presence: true
  validates :reflectable_type, inclusion: { in: REFLECTABLE_TYPES }, allow_nil: true

  before_validation :derive_participant_from_user, on: :create
  before_validation :derive_user_from_participant, on: :create
  before_create { self.submitted_at ||= Time.current }

  scope :by_participant, -> { where(author_type: "participant") }
  scope :by_coach, -> { where(author_type: "coach") }
  scope :recent, -> { order(submitted_at: :desc) }

  def reflectable_label
    case reflectable
    when EventSession   then reflectable.display_title
    when GamePlay       then reflectable.connection_game.name
    when Video          then reflectable.title
    when WelcomeCheckIn then "Welcome check-in #{reflectable.created_at.strftime('%b %-d')}"
    end
  end

  private

  def derive_participant_from_user
    self.participant ||= user&.participant
  end

  def derive_user_from_participant
    self.user ||= participant&.user
  end
end
