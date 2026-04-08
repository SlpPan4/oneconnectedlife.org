# == Schema Information
#
# Table name: users
#
#  id                             :integer          not null, primary key
#  admin                          :boolean          default(FALSE), not null
#  banned_at                      :datetime
#  bot                            :boolean          default(FALSE), not null
#  coach_approved                 :boolean          default(FALSE), not null
#  coach_requested_at             :datetime
#  email_address                  :string           not null
#  end_of_day_hour                :integer          default(18), not null
#  estimated_promise_keeping_rate :integer
#  handle                         :string
#  name                           :string           not null
#  onboarding_completed           :boolean          default(FALSE), not null
#  onboarding_phase               :string
#  password_digest                :string
#  phone_number                   :string
#  promise_definition             :text
#  provider                       :string
#  satisfaction_target            :integer          default(85), not null
#  time_format                    :string           not null
#  timezone                       :string           default("UTC"), not null
#  uid                            :string
#  created_at                     :datetime         not null
#  updated_at                     :datetime         not null
#  coach_id                       :integer
#
# Indexes
#
#  index_users_on_coach_id          (coach_id)
#  index_users_on_email_address     (email_address) UNIQUE
#  index_users_on_handle            (handle) UNIQUE
#  index_users_on_provider_and_uid  (provider,uid) UNIQUE
#
# Foreign Keys
#
#  coach_id  (coach_id => users.id)
#
class User < ApplicationRecord
  has_secure_password validations: false
  generates_token_for :magic_login, expires_in: 10.minutes do
    updated_at.to_f
  end

  validates :password, presence: true, length: { maximum: 72 }, confirmation: true, on: :create, if: -> { provider.blank? }
  validates :password, length: { maximum: 72 }, confirmation: true, allow_nil: true, on: :update

  has_many :sessions, dependent: :destroy
  has_many :module_registrations, dependent: :destroy
  has_many :aktions, dependent: :destroy
  has_many :action_teams, dependent: :destroy
  has_one :action_game_profile, dependent: :destroy
  has_one :google_calendar_connection, dependent: :destroy

  has_many :customer_relationships_as_customer, class_name: "CustomerRelationship", foreign_key: :customer_id, dependent: :destroy
  has_many :customer_relationships_as_performer, class_name: "CustomerRelationship", foreign_key: :performer_id, dependent: :destroy
  has_many :performers, through: :customer_relationships_as_customer, source: :performer
  has_many :customers, through: :customer_relationships_as_performer, source: :customer

  has_many :promises_as_performer, class_name: "Promise", foreign_key: :performer_id, dependent: :destroy
  has_many :promises_as_customer, class_name: "Promise", foreign_key: :customer_id, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :invitations, foreign_key: :inviter_id, dependent: :destroy
  has_many :challenge_enrollments, dependent: :destroy
  has_many :challenges, through: :challenge_enrollments
  belongs_to :coach, class_name: "User", optional: true
  has_many :coachees, class_name: "User", foreign_key: :coach_id
  has_one :participant, dependent: :destroy
  has_many :profile_widgets, dependent: :destroy
  has_many :life_updates, dependent: :destroy
  has_many :videos, foreign_key: :uploader_id, dependent: :nullify
  has_many :friendships, dependent: :destroy
  has_many :friends_reflections, dependent: :destroy
  has_many :reflections, dependent: :destroy
  has_many :comments, dependent: :destroy

  # Welcome What Is
  has_one :welcome_profile, dependent: :destroy
  has_many :welcome_strategies, dependent: :destroy
  has_many :welcome_resources, dependent: :destroy
  has_many :welcome_check_ins, dependent: :destroy
  has_many :welcome_partnerships_as_user, class_name: "WelcomePartnership", foreign_key: :user_id, dependent: :destroy
  has_many :welcome_partnerships_as_partner, class_name: "WelcomePartnership", foreign_key: :partner_id, dependent: :destroy
  has_many :welcome_team_memberships, dependent: :destroy
  has_many :welcome_teams, through: :welcome_team_memberships

  # Missing Manual
  has_one :missing_manual_profile, dependent: :destroy
  has_many :missing_manual_entries, dependent: :destroy
  has_many :missing_manual_shares_as_owner,     class_name: "MissingManualShare", foreign_key: :owner_id,     dependent: :destroy
  has_many :missing_manual_shares_as_recipient, class_name: "MissingManualShare", foreign_key: :recipient_id, dependent: :destroy

  # Phone verification (shared across modules)
  has_many :phone_verifications, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :phone_number, with: ->(p) { p&.gsub(/\s/, "")&.presence }
  normalizes :timezone, with: ->(tz) {
    zone = ActiveSupport::TimeZone[tz.strip]
    zone ? tz.strip : "UTC"
  }
  normalizes :handle, with: ->(h) { h.strip.downcase.gsub(/[^a-z0-9-]/, "") }

  before_validation :generate_handle, on: :create
  before_validation :set_default_time_format, on: :create
  after_create :assign_fernando_as_customer
  after_create :send_welcome_email

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true
  validates :handle, presence: true, uniqueness: true,
            format: { with: /\A[a-z0-9][a-z0-9-]*[a-z0-9]\z/, message: "must be lowercase letters, numbers, and hyphens" },
            length: { in: 2..30 }
  validates :phone_number, format: { with: /\A\+\d{10,15}\z/, message: "must be in international format (e.g., +31612345678)" }, allow_blank: true
  validates :end_of_day_hour, inclusion: { in: 17..22 }
  validates :satisfaction_target, inclusion: { in: 50..100 }
  validates :time_format, inclusion: { in: %w[12h 24h] }

  # Rails timezone names that default to 12-hour clock display.
  # US, Canada, Mexico (mostly), Australia, NZ, Philippines, Hawaii, Pacific US territories.
  TWELVE_HOUR_TIMEZONES = (
    ActiveSupport::TimeZone.us_zones.map(&:name) + [
      "Atlantic Time (Canada)", "Newfoundland", "Saskatchewan",
      "Mexico City", "Tijuana", "Mazatlan", "Monterrey", "Chihuahua",
      "Adelaide", "Brisbane", "Canberra", "Darwin", "Hobart",
      "Melbourne", "Perth", "Sydney",
      "Auckland", "Wellington", "Fiji",
      "Guam", "American Samoa", "Midway Island"
    ]
  ).uniq.freeze

  def self.default_time_format_for_timezone(tz_name)
    TWELVE_HOUR_TIMEZONES.include?(tz_name.to_s) ? "12h" : "24h"
  end
  validate :email_domain_not_blocked, on: :create

  scope :bots, -> { where(bot: true) }
  scope :approved_coaches, -> { where(coach_approved: true) }

  validate :coach_cannot_be_self

  def bot?
    bot
  end

  def coach?
    coach_approved?
  end

  def admin?
    admin
  end

  def calendar_sync_active?
    google_calendar_connection&.active? || false
  end

  def has_password?
    password_digest.present?
  end

  def has_phone_number?
    phone_number.present?
  end

  def phone_verified?
    return false unless phone_number.present?

    phone_verifications.verified.where(phone_number: phone_number).exists?
  end

  def display_name
    name
  end

  def gravatar_url(size: 32)
    hash = Digest::MD5.hexdigest(email_address.downcase)
    "https://www.gravatar.com/avatar/#{hash}?s=#{size}&d=mp"
  end

  def module_enabled?(key)
    module_registrations.active.exists?(module_key: key.to_s)
  end

  def enable_module!(key)
    module_registrations.find_or_create_by!(module_key: key.to_s)
  end

  def disable_module!(key)
    module_registrations.where(module_key: key.to_s).update_all(status: "disabled")
  end

  def action_game_profile!
    action_game_profile || create_action_game_profile!
  end

  def missing_manual_profile!
    missing_manual_profile || create_missing_manual_profile!
  end

  def active_welcome_partnership
    WelcomePartnership.active
      .where("user_id = ? OR partner_id = ?", id, id)
      .first
  end

  def active_welcome_teams
    welcome_teams.merge(WelcomeTeam.active)
                 .merge(WelcomeTeamMembership.active)
  end

  def enabled_modules
    module_registrations.active.map(&:definition)
  end

  def visible_modules
    module_registrations.active.visible.map(&:definition)
  end

  def active_customers
    customers.merge(CustomerRelationship.active)
  end

  def banned?
    banned_at.present?
  end

  def ban!
    update!(banned_at: Time.current)
    sessions.destroy_all
  end

  def unban!
    update!(banned_at: nil)
  end

  def enabled_widgets
    profile_widgets.where(enabled: true).order(:position)
  end

  def widget_enabled?(key)
    profile_widgets.exists?(widget_key: key.to_s, enabled: true)
  end

  private

  def set_default_time_format
    self.time_format ||= self.class.default_time_format_for_timezone(timezone)
  end

  def generate_handle
    return if handle.present?

    parts = name.to_s.strip.split
    base = if parts.length > 1
      "#{parts.first}-#{parts.last[0]}".downcase.gsub(/[^a-z0-9-]/, "")
    else
      parts.first.to_s.downcase.gsub(/[^a-z0-9-]/, "")
    end
    base = "user" if base.blank?

    candidate = base
    n = 2
    while User.where(handle: candidate).where.not(id: id).exists?
      candidate = "#{base}#{n}"
      n += 1
    end
    self.handle = candidate
  end

  def coach_cannot_be_self
    errors.add(:coach_id, "can't be yourself") if coach_id.present? && coach_id == id
  end

  def email_domain_not_blocked
    domain = email_address.to_s.split("@").last&.downcase
    return if domain.blank?

    blocked = YAML.load_file(Rails.root.join("config/blocked_email_domains.yml"))
    if blocked.include?(domain)
      errors.add(:email_address, "is not allowed. Please use a different email address.")
    end
  end

  def send_welcome_email
    return if bot?

    UserMailer.welcome(self).deliver_later
  end

  def assign_fernando_as_customer
    return if bot?

    fernando = User.find_by(bot: true)
    return unless fernando

    CustomerRelationship.create!(
      customer: fernando,
      performer: self,
      status: "active",
      initiated_by: "system"
    )
  end
end
