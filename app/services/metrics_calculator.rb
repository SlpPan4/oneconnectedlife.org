class MetricsCalculator
  def initialize(user, days: 30, scope: nil)
    @user = user
    @since = days.days.ago
    @scope = scope
  end

  def satisfaction_rate
    total = resolved_promises.count
    return nil if total == 0

    satisfied = resolved_promises.where(status: %w[satisfied cancelled]).count
    (satisfied.to_f / total * 100).round(1)
  end

  def recovery_rate
    renegotiated = resolved_promises
      .joins(:versions)
      .where(promise_versions: { action: "renegotiation_confirmed" })
      .distinct
      .count
    lapsed = resolved_promises.where(status: "lapsed").count
    total = renegotiated + lapsed
    return nil if total == 0

    (renegotiated.to_f / total * 100).round(1)
  end

  def active_count
    performer_promises.where(status: "in_progress").count
  end

  def streak_to_target(target_pct)
    total = resolved_promises.count
    return nil if total == 0

    satisfied = resolved_promises.where(status: %w[satisfied cancelled]).count
    target = target_pct / 100.0
    return 0 if total > 0 && (satisfied.to_f / total) >= target

    needed = ((target * total - satisfied) / (1 - target)).ceil
    [ needed, 0 ].max
  end

  def awaiting_action_as_customer
    Promise.where(customer: @user)
           .where(status: %w[acceptance_pending fulfilled_pending renegotiating cancel_proposed])
  end

  private

  def performer_promises
    @scope || Promise.where(performer: @user)
  end

  def resolved_promises
    performer_promises
      .where(status: %w[satisfied cancelled lapsed])
      .where("promises.updated_at >= ?", @since)
  end
end
