class ChallengeCheckInJob < ApplicationJob
  queue_as :default

  def perform
    ChallengeEnrollment.active
      .where("accepted_at <= ?", 24.hours.ago)
      .includes(:challenge, :user)
      .find_each do |enrollment|
        # Update progress before sending
        ChallengeVerifier.check(enrollment)
        enrollment.reload

        # Only send if still active (verifier might have completed/failed it)
        next unless enrollment.status == "active"

        ChallengeMailer.check_in(enrollment).deliver_later
      end
  end
end
