class PromiseDashboardController < ApplicationController
  include RequireModule
  requires_module :promise_tracker
  def show
    @mode = params[:mode].in?(%w[practice real]) ? params[:mode] : default_mode

    base_promises = promises_for_mode(@mode)
    @metrics = MetricsCalculator.new(Current.user, scope: base_promises)
    @active_promises = base_promises
      .where.not(status: %w[satisfied cancelled lapsed declined])
      .order(:deadline)
    @all_promises = base_promises.order(updated_at: :desc)
    @awaiting_action = @metrics.awaiting_action_as_customer.includes(:performer).order(:deadline)

    # Challenges
    @active_enrollments = Current.user.challenge_enrollments.active.includes(:challenge)

    # Customer view data
    @client_summaries = build_client_summaries if has_clients?
  end

  private

  def default_mode
    has_real_promises? ? "real" : "practice"
  end

  def has_real_promises?
    Current.user.promises_as_performer
      .joins(:customer).where(users: { bot: false }).exists?
  end

  def promises_for_mode(mode)
    if mode == "practice"
      Current.user.promises_as_performer.joins(:customer).where(users: { bot: true })
    else
      Current.user.promises_as_performer.joins(:customer).where(users: { bot: false })
    end
  end

  def has_clients?
    non_bot_client_relationships.exists?
  end

  def non_bot_client_relationships
    Current.user.customer_relationships_as_customer.active
      .joins(:performer)
      .where(users: { bot: false })
  end

  def build_client_summaries
    non_bot_client_relationships
      .includes(:performer)
      .map do |rel|
        metrics = MetricsCalculator.new(rel.performer)
        {
          performer: rel.performer,
          relationship: rel,
          satisfaction_rate: metrics.satisfaction_rate,
          recovery_rate: metrics.recovery_rate,
          active_count: metrics.active_count
        }
      end
  end
end
