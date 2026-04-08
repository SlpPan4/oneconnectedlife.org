# == Schema Information
#
# Table name: aktions
#
#  id               :integer          not null, primary key
#  break_activities :json
#  choice_confirmed :boolean          default(FALSE), not null
#  completed        :boolean          default(FALSE), not null
#  flow_notes       :text
#  flow_score       :integer
#  focus            :string
#  timeslot         :datetime         not null
#  value_notes      :text
#  value_score      :integer
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  action_team_id   :integer
#  google_event_id  :string
#  user_id          :integer          not null
#  verb_id          :integer
#
# Indexes
#
#  index_aktions_on_action_team_id        (action_team_id)
#  index_aktions_on_user_id               (user_id)
#  index_aktions_on_user_id_and_timeslot  (user_id,timeslot) UNIQUE
#  index_aktions_on_verb_id               (verb_id)
#
# Foreign Keys
#
#  action_team_id  (action_team_id => action_teams.id)
#  user_id         (user_id => users.id)
#  verb_id         (verb_id => verbs.id)
#
class Aktion < ApplicationRecord
  belongs_to :user
  belongs_to :verb, optional: true
  belongs_to :action_team, optional: true
  alias_attribute :team_id, :action_team_id
  alias_method :team, :action_team

  attr_accessor :force_broadcast

  before_validation :infer_team_from_verb, on: :create

  after_create_commit :broadcast_dashboard_refresh
  after_update_commit :broadcast_dashboard_refresh, unless: :skip_broadcast?

  after_create_commit :enqueue_calendar_sync_on_create, if: :calendar_sync_eligible?
  after_update_commit :enqueue_calendar_sync_on_update, if: :should_enqueue_calendar_update?
  after_destroy_commit :enqueue_calendar_delete, if: :calendar_delete_eligible?

  validates :timeslot, presence: true, uniqueness: { scope: :user_id }
  validates :choice_confirmed, acceptance: { accept: true, message: "You must freely choose to play." }
  validates :flow_score, inclusion: { in: 1..6 }, allow_nil: true
  validates :value_score, inclusion: { in: 1..6 }, allow_nil: true

  scope :by_timeslot, -> { order(timeslot: :desc) }
  scope :today, -> { where(timeslot: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :for_date, ->(date) { where(timeslot: date.beginning_of_day..date.end_of_day) }
  scope :completed, -> { where(completed: true) }

  def self.current_timeslot(t = nil)
    t ||= Time.current
    if t.min < 30
      t.at_beginning_of_hour
    else
      t.at_beginning_of_hour + 30.minutes
    end
  end

  def self.next_timeslot(t = nil)
    current_timeslot(t) + 30.minutes
  end

  # Returns next_timeslot if within last 30 seconds of the current slot,
  # otherwise current_timeslot. Used when creating a new aktion so the user
  # can commit early.
  def self.committable_timeslot(t = nil)
    t ||= Time.current
    seconds_into_slot = (t.min % 30) * 60 + t.sec
    seconds_into_slot >= 1770 ? next_timeslot(t) : current_timeslot(t)
  end

  def self.for_current_slot(user)
    find_by(user: user, timeslot: current_timeslot)
  end

  # Finds aktion for the current slot, or if in the last 30 seconds,
  # also checks the next slot (early commit).
  def self.for_active_slot(user, t = nil)
    t ||= Time.current
    for_current_slot(user) || for_early_committed_slot(user, t)
  end

  def self.for_early_committed_slot(user, t = nil)
    t ||= Time.current
    seconds_into_slot = (t.min % 30) * 60 + t.sec
    return nil unless seconds_into_slot >= 1770

    find_by(user: user, timeslot: next_timeslot(t))
  end

  # Returns 48 timeslot DateTimes for a given date (one per 30-min slot)
  def self.todays_grid(timezone, date = nil)
    date ||= Time.current.in_time_zone(timezone).to_date
    midnight = date.in_time_zone(timezone).beginning_of_day
    (0..47).map { |i| midnight + (i * 30).minutes }
  end

  # Returns { timeslot => aktion } hash for a user's day (single query)
  def self.day_map(user, timezone, date = nil)
    grid = todays_grid(timezone, date)
    user.aktions.where(timeslot: grid.first..grid.last + 29.minutes).index_by(&:timeslot)
  end

  def combined_score
    return nil unless flow_score && value_score
    flow_score + value_score
  end

  def display_title(timezone)
    time = timeslot.in_time_zone(timezone).strftime("%-l:%M%P")
    "#{time} #{focus}"
  end

  private

  AUTOSAVE_FIELDS = %w[flow_score flow_notes value_score value_notes break_activities].freeze
  CALENDAR_SYNCED_FIELDS = %w[focus verb_id flow_score value_score flow_notes value_notes timeslot].freeze

  def calendar_sync_eligible?
    user&.calendar_sync_active?
  end

  def should_enqueue_calendar_update?
    calendar_sync_eligible? && (saved_changes.keys & CALENDAR_SYNCED_FIELDS).any?
  end

  def calendar_delete_eligible?
    user&.calendar_sync_active? && google_event_id.present?
  end

  def enqueue_calendar_sync_on_create
    SyncAktionToCalendarJob.perform_later(id, action: :upsert)
  end

  def enqueue_calendar_sync_on_update
    SyncAktionToCalendarJob.perform_later(id, action: :upsert)
  end

  def enqueue_calendar_delete
    SyncAktionToCalendarJob.perform_later(id, action: :delete, event_id: google_event_id, user_id: user_id)
  end

  def skip_broadcast?
    !force_broadcast && only_autosave_fields_changed?
  end

  def only_autosave_fields_changed?
    (saved_changes.keys - %w[updated_at] - AUTOSAVE_FIELDS).empty?
  end

  def broadcast_dashboard_refresh
    Turbo::StreamsChannel.broadcast_action_to("action_dashboard_user_#{user_id}", action: "refresh")
  end

  def infer_team_from_verb
    return if action_team_id.present?
    return unless verb&.action_team_id

    self.action_team_id = verb.action_team_id
  end
end
