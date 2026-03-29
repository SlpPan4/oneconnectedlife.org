require "rails_helper"

RSpec.describe ChallengeMailer, type: :mailer do
  let(:user) { create(:user) }
  let(:challenge) { create(:challenge, :fifteen_in_seven) }
  let(:enrollment) do
    create(:challenge_enrollment,
      user: user,
      challenge: challenge,
      accepted_at: 2.days.ago,
      ends_at: 5.days.from_now,
      progress_data: { "promises_made" => 6, "promises_kept" => 4 })
  end

  describe "check_in" do
    let(:mail) { ChallengeMailer.check_in(enrollment) }

    it "sends to the user" do
      expect(mail.to).to eq([ user.email_address ])
    end

    it "includes day number in subject" do
      expect(mail.subject).to match(/Day \d+ of 7/)
    end

    it "includes progress in body" do
      expect(mail.body.encoded).to include("6")
      expect(mail.body.encoded).to include("4")
    end
  end

  describe "completed" do
    let(:mail) { ChallengeMailer.completed(enrollment) }

    it "has a celebratory subject" do
      expect(mail.subject).to eq("You did it!")
    end

    it "includes the reward text" do
      expect(mail.body.encoded).to include(challenge.reward_text)
    end
  end

  describe "failed" do
    let(:mail) { ChallengeMailer.failed(enrollment) }

    it "has an encouraging subject" do
      expect(mail.subject).to eq("Your challenge ended")
    end

    it "includes progress summary" do
      expect(mail.body.encoded).to include("6")
      expect(mail.body.encoded).to include("4")
    end

    it "suggests trying again" do
      expect(mail.body.encoded).to include("try again")
    end
  end
end
