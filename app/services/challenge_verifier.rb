class ChallengeVerifier
  def self.check(enrollment)
    new(enrollment).check
  end

  def initialize(enrollment)
    @enrollment = enrollment
    @user = enrollment.user
    @challenge = enrollment.challenge
  end

  def check
    result = send("check_#{@challenge.verification_key}")
    @enrollment.update!(progress_data: result[:progress])

    if result[:met]
      @enrollment.completed!
      ChallengeMailer.completed(@enrollment).deliver_later
    elsif @enrollment.ends_at <= Time.current
      @enrollment.failed!
      ChallengeMailer.failed(@enrollment).deliver_later
    end

    result
  end

  private

  def check_fifteen_in_seven
    promises = @user.promises_as_performer
      .where(created_at: @enrollment.accepted_at..@enrollment.ends_at)
    made = promises.count
    kept = promises.where(status: %w[satisfied cancelled]).count

    {
      met: made >= @challenge.target_count && kept >= @challenge.effective_threshold,
      progress: { promises_made: made, promises_kept: kept }
    }
  end

  def check_first_customer
    has_non_bot_customer = @user.customer_relationships_as_performer
      .joins(:customer).where(users: { bot: false }).exists?

    has_accepted_promise = has_non_bot_customer && Promise
      .where("(performer_id = ? AND customer_id IN (?)) OR (customer_id = ? AND performer_id IN (?))",
        @user.id, non_bot_customer_ids, @user.id, non_bot_customer_ids)
      .where(status: %w[in_progress fulfilled_pending satisfied renegotiating cancel_proposed cancelled])
      .exists?

    {
      met: has_non_bot_customer && has_accepted_promise,
      progress: { has_customer: has_non_bot_customer, has_accepted_promise: has_accepted_promise || false }
    }
  end

  def non_bot_customer_ids
    @non_bot_customer_ids ||= @user.customers.where(bot: false).pluck(:id)
  end
end
