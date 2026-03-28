class ChallengesController < ApplicationController
  include RequireModule
  requires_module :promise_tracker
  def index
    @available_challenges = Challenge.available
    @enrollments = Current.user.challenge_enrollments.includes(:challenge).order(created_at: :desc)
    @active_enrollments = @enrollments.active
  end

  def enroll
    challenge = Challenge.available.find(params[:id])

    if Current.user.challenge_enrollments.active.exists?(challenge: challenge)
      redirect_to challenges_path, alert: "You're already doing this one."
      return
    end

    now = Time.current
    Current.user.challenge_enrollments.create!(
      challenge: challenge,
      accepted_at: now,
      ends_at: now + challenge.duration_days.days,
      status: "active"
    )

    redirect_to challenges_path, notice: "Challenge accepted! You have #{challenge.duration_days} days."
  end
end
