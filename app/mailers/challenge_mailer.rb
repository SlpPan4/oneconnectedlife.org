class ChallengeMailer < ApplicationMailer
  def check_in(enrollment)
    @enrollment = enrollment
    @challenge = enrollment.challenge
    @user = enrollment.user
    @progress = enrollment.progress_data || {}
    @day = enrollment.day_number

    mail(to: @user.email_address, subject: "Day #{@day} of #{@challenge.duration_days} — your challenge update")
  end

  def completed(enrollment)
    @enrollment = enrollment
    @challenge = enrollment.challenge
    @user = enrollment.user

    mail(to: @user.email_address, subject: "You did it!")
  end

  def failed(enrollment)
    @enrollment = enrollment
    @challenge = enrollment.challenge
    @user = enrollment.user
    @progress = enrollment.progress_data || {}

    mail(to: @user.email_address, subject: "Your challenge ended")
  end
end
