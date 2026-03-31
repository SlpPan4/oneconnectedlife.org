require "rails_helper"

RSpec.describe MagicLinkMailer, type: :mailer do
  let(:user) { create(:user) }

  describe "#login_link" do
    let(:mail) { described_class.login_link(user) }

    it "sends to the user's email" do
      expect(mail.to).to eq([ user.email_address ])
    end

    it "has the correct subject" do
      expect(mail.subject).to eq("Your login link for One Connected Life")
    end

    it "includes a magic link URL in the body" do
      expect(mail.body.encoded).to include("magic_links/")
    end

    it "mentions the expiry" do
      expect(mail.body.encoded).to include("10 minutes")
    end
  end
end
