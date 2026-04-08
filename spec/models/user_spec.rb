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
require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email_address) }
    it { is_expected.to validate_uniqueness_of(:email_address).case_insensitive }
  end

  describe "scopes" do
    let!(:regular_user) { create(:user) }
    let!(:bot) { create(:user, :bot) }

    describe ".bots" do
      it "returns bot users" do
        expect(User.bots).to contain_exactly(bot)
      end
    end

    describe ".approved_coaches" do
      it "returns only users with coach_approved=true" do
        approved = create(:user, coach_approved: true)
        _unapproved = create(:user, coach_approved: false)
        expect(User.approved_coaches).to contain_exactly(approved)
      end
    end
  end

  describe "coach relationship" do
    describe "#coach?" do
      it "is true when coach_approved" do
        expect(build(:user, coach_approved: true).coach?).to be true
      end

      it "is false when not coach_approved" do
        expect(build(:user, coach_approved: false).coach?).to be false
      end
    end

    describe "self-coaching validation" do
      it "rejects assigning yourself as your own coach" do
        user = create(:user)
        user.coach_id = user.id
        expect(user).not_to be_valid
        expect(user.errors[:coach_id]).to include("can't be yourself")
      end

      it "allows another user as coach" do
        coach = create(:user, coach_approved: true)
        user = create(:user)
        user.coach = coach
        expect(user).to be_valid
      end

      it "allows nil coach" do
        user = create(:user)
        user.coach_id = nil
        expect(user).to be_valid
      end
    end
  end

  describe "#assign_fernando_as_customer" do
    it "auto-creates a relationship with Fernando for new users" do
      bot = create(:user, :bot)
      user = create(:user)
      rel = user.customer_relationships_as_performer.find_by(customer: bot)
      expect(rel).to be_present
      expect(rel.status).to eq("active")
    end

    it "does not create a relationship for bot users" do
      bot = create(:user, :bot)
      expect(bot.customer_relationships_as_performer.count).to eq(0)
    end
  end

  describe "#banned?" do
    it "returns true when banned_at is set" do
      user = build(:user, banned_at: Time.current)
      expect(user).to be_banned
    end

    it "returns false when banned_at is nil" do
      user = build(:user, banned_at: nil)
      expect(user).not_to be_banned
    end
  end

  describe "#ban!" do
    it "sets banned_at and destroys all sessions" do
      user = create(:user)
      # Create a session by signing in
      user.sessions.create!(user_agent: "test", ip_address: "127.0.0.1")
      expect(user.sessions.count).to eq(1)

      user.ban!
      expect(user.reload).to be_banned
      expect(user.sessions.count).to eq(0)
    end
  end

  describe "#unban!" do
    it "clears banned_at" do
      user = create(:user, :banned)
      user.unban!
      expect(user.reload).not_to be_banned
    end
  end

  describe "email domain blocklist" do
    it "rejects blocked email domains on create" do
      user = build(:user, email_address: "spam@mailbox.in.ua")
      expect(user).not_to be_valid
      expect(user.errors[:email_address]).to include("is not allowed. Please use a different email address.")
    end

    it "allows non-blocked email domains" do
      user = build(:user, email_address: "legit@gmail.com")
      expect(user).to be_valid
    end
  end

  describe "time_format" do
    describe ".default_time_format_for_timezone" do
      it "returns 12h for US timezones" do
        expect(User.default_time_format_for_timezone("Eastern Time (US & Canada)")).to eq("12h")
        expect(User.default_time_format_for_timezone("Pacific Time (US & Canada)")).to eq("12h")
        expect(User.default_time_format_for_timezone("Hawaii")).to eq("12h")
      end

      it "returns 12h for Australia and New Zealand" do
        expect(User.default_time_format_for_timezone("Sydney")).to eq("12h")
        expect(User.default_time_format_for_timezone("Auckland")).to eq("12h")
      end

      it "returns 24h for European timezones" do
        expect(User.default_time_format_for_timezone("London")).to eq("24h")
        expect(User.default_time_format_for_timezone("Amsterdam")).to eq("24h")
        expect(User.default_time_format_for_timezone("Paris")).to eq("24h")
      end

      it "returns 24h for UTC and unknown zones" do
        expect(User.default_time_format_for_timezone("UTC")).to eq("24h")
        expect(User.default_time_format_for_timezone(nil)).to eq("24h")
      end
    end

    it "sets default time_format on create based on timezone" do
      user = create(:user, timezone: "Sydney", time_format: nil)
      expect(user.time_format).to eq("12h")

      user = create(:user, timezone: "Amsterdam", time_format: nil)
      expect(user.time_format).to eq("24h")
    end

    it "respects an explicitly set time_format on create" do
      user = create(:user, timezone: "Amsterdam", time_format: "12h")
      expect(user.time_format).to eq("12h")
    end

    it "validates inclusion in 12h/24h" do
      user = build(:user, time_format: "bogus")
      expect(user).not_to be_valid
      expect(user.errors[:time_format]).to be_present
    end
  end

  describe "email normalization" do
    it "strips and downcases email" do
      user = create(:user, email_address: " FOO@BAR.COM ")
      expect(user.email_address).to eq("foo@bar.com")
    end
  end
end
