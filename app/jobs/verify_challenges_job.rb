class VerifyChallengesJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find_by(id: user_id)
    return unless user

    user.challenge_enrollments.active.includes(:challenge).find_each do |enrollment|
      ChallengeVerifier.check(enrollment)
    end
  end
end
