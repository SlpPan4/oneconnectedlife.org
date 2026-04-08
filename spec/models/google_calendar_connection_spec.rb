# == Schema Information
#
# Table name: google_calendar_connections
#
#  id                 :integer          not null, primary key
#  access_token       :text
#  broken_reason      :text
#  google_email       :string
#  last_synced_at     :datetime
#  refresh_token      :text
#  scopes             :string
#  sync_enabled       :boolean          default(TRUE), not null
#  sync_status        :string           default("active"), not null
#  token_expires_at   :datetime
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  google_calendar_id :string
#  user_id            :integer          not null
#
# Indexes
#
#  index_google_calendar_connections_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "rails_helper"

RSpec.describe GoogleCalendarConnection do
  describe "validations" do
    subject { build(:google_calendar_connection) }

    it { is_expected.to be_valid }

    it "validates sync_status inclusion" do
      subject.sync_status = "bogus"
      expect(subject).not_to be_valid
    end

    it "validates unique user" do
      user = create(:user)
      create(:google_calendar_connection, user: user)
      dup = build(:google_calendar_connection, user: user)
      expect(dup).not_to be_valid
    end
  end

  describe "#active?" do
    it "is true when status=active, enabled, and token present" do
      expect(build(:google_calendar_connection).active?).to be true
    end

    it "is false when sync_enabled is false" do
      expect(build(:google_calendar_connection, :disabled).active?).to be false
    end

    it "is false when sync_status is not active" do
      expect(build(:google_calendar_connection, :broken).active?).to be false
    end

    it "is false when refresh_token is blank" do
      expect(build(:google_calendar_connection, refresh_token: nil).active?).to be false
    end
  end

  describe "#mark_broken!" do
    it "sets status and stores reason" do
      c = create(:google_calendar_connection)
      c.mark_broken!("token revoked by user")
      expect(c.reload.sync_status).to eq("broken")
      expect(c.broken_reason).to eq("token revoked by user")
    end
  end

  describe "encryption" do
    it "stores refresh_token encrypted at rest" do
      c = create(:google_calendar_connection, refresh_token: "plaintext-token")
      raw = ActiveRecord::Base.connection.execute("SELECT refresh_token FROM google_calendar_connections WHERE id = #{c.id}").first["refresh_token"]
      expect(raw).not_to include("plaintext-token")
      expect(c.reload.refresh_token).to eq("plaintext-token")
    end
  end
end
