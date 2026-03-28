# Preview all emails at http://localhost:3000/rails/mailers/challenge_mailer
class ChallengeMailerPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/challenge_mailer/check_in
  def check_in
    ChallengeMailer.check_in
  end

  # Preview this email at http://localhost:3000/rails/mailers/challenge_mailer/completed
  def completed
    ChallengeMailer.completed
  end

  # Preview this email at http://localhost:3000/rails/mailers/challenge_mailer/failed
  def failed
    ChallengeMailer.failed
  end

end
