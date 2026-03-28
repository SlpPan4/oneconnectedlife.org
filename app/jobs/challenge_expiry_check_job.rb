class ChallengeExpiryCheckJob < ApplicationJob
  queue_as :default

  def perform
    ChallengeEnrollment.active.where("ends_at <= ?", Time.current).find_each do |enrollment|
      ChallengeVerifier.check(enrollment)
    end
  end
end
