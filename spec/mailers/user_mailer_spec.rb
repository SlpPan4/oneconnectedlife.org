require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  describe "welcome" do
    let(:user) { create(:user) }
    let(:mail) { UserMailer.welcome(user) }

    it "sends to the user's email" do
      expect(mail.to).to eq([ user.email_address ])
    end

    it "has the right subject" do
      expect(mail.subject).to eq("Welcome to Formal Promises")
    end

    it "includes the user's name" do
      expect(mail.body.encoded).to include(user.name)
    end

    it "mentions Fernando" do
      expect(mail.body.encoded).to include("Fernando")
    end
  end
end
