class CustomerAccountabilityService
  def self.record_missed_confirmation(promise)
    relationship = CustomerRelationship.find_by(
      customer_id: promise.customer_id,
      performer_id: promise.performer_id
    )
    return unless relationship
    return if relationship.customer.bot?
    return if relationship.status == "suspended"

    relationship.increment!(:missed_confirmations)

    if relationship.missed_confirmations >= 3 && relationship.probation_at.present? &&
       relationship.probation_at > 30.days.ago
      relationship.suspend!
      NotificationService.customer_suspended(relationship)
    elsif relationship.missed_confirmations >= 2 && relationship.probation_at.nil?
      relationship.update!(probation_at: Time.current)
      NotificationService.customer_probation(relationship)
    end
  end
end
