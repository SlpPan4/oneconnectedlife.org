module OnboardingProgression
  extend ActiveSupport::Concern

  private

  # Phases: create_promise → report → renegotiate → fulfill_tps → complete
  def advance_onboarding(promise)
    return unless Current.user.onboarding_phase.present?

    case Current.user.onboarding_phase
    when "create_promise"
      if action_name == "fulfill"
        # Auto-confirm satisfaction — user already learned about the acceptance cycle
        FernandoAutoResponder.handle(promise)
        Current.user.update!(onboarding_phase: "report")
        create_renegotiation_tutorial_promise
      end
    when "report"
      if action_name == "report"
        # Fernando acknowledges the report immediately
        FernandoAutoResponder.handle(promise)
        Current.user.update!(onboarding_phase: "renegotiate")
      end
    when "renegotiate"
      if action_name == "propose_renegotiation"
        # Auto-confirm renegotiation — keep the tutorial moving
        FernandoAutoResponder.handle(promise)
        Current.user.update!(onboarding_phase: "fulfill_tps")
      end
    when "fulfill_tps"
      if action_name == "fulfill"
        # Auto-confirm satisfaction on TPS promise
        FernandoAutoResponder.handle(promise)
        create_final_tutorial_promises
        Current.user.update!(onboarding_phase: "complete", onboarding_completed: true)
      end
    end
  end

  def onboarding_redirect_after_create(promise)
    return nil unless Current.user.onboarding_phase.present?

    case Current.user.onboarding_phase
    when "create_promise"
      promises_root_path(mode: "practice")
    else
      promise
    end
  end

  def onboarding_redirect_after_action(promise)
    return nil unless Current.user.onboarding_phase.present?

    case Current.user.onboarding_phase
    when "report"
      if action_name == "fulfill"
        # After fulfilling first promise, go to dashboard to see the result
        return promises_root_path(mode: "practice")
      end
    when "fulfill_tps"
      if action_name == "propose_renegotiation"
        # Stay on TPS promise to see the diff
        return promise_path(promise)
      end
    when "complete"
      if action_name == "fulfill"
        # After fulfilling TPS, go to dashboard for the scorecard
        return promises_root_path(mode: "practice")
      end
    end
    nil
  end

  def create_renegotiation_tutorial_promise
    fernando = Current.user.active_customers.find_by(bot: true)
    return unless fernando

    promise = PromiseService.create(
      performer: Current.user,
      customer: fernando,
      params: {
        title: "Finish the TPS report with the new cover sheet",
        conditions_of_satisfaction: "TPS report completed, new cover sheet attached, submitted to Lumbergh by end of day",
        so_that: "The department has consistent formatting on all TPS reports going forward",
        deadline: 4.days.from_now,
        promise_type: "other"
      }
    )
    return unless promise.persisted?
    # Accept immediately — user already learned about acceptance on their first promise
    FernandoAutoResponder.handle(promise)
  end

  def create_final_tutorial_promises
    fernando = Current.user.active_customers.find_by(bot: true)
    return unless fernando

    # "Submit expense report to Linda" — satisfied, was renegotiated
    expense = create_resolved_tutorial_promise(
      fernando: fernando,
      title: "Submit expense report to Linda",
      conditions_of_satisfaction: "All receipts attached, submitted through the portal",
      so_that: "Finance can close the books on time",
      status: "satisfied"
    )
    if expense
      expense.versions.create!(
        version_number: 3, actor: fernando, action: "renegotiation_confirmed",
        title: expense.title, conditions_of_satisfaction: expense.conditions_of_satisfaction,
        so_that: expense.so_that, deadline: expense.deadline
      )
    end

    # "Call mom on Sunday" — satisfied, no renegotiation
    create_resolved_tutorial_promise(
      fernando: fernando,
      title: "Call mom on Sunday",
      conditions_of_satisfaction: "Had a real conversation, not just a text",
      so_that: "I stay connected with family",
      status: "satisfied"
    )

    # "No sugar today" — lapsed
    create_resolved_tutorial_promise(
      fernando: fernando,
      title: "No sugar today",
      conditions_of_satisfaction: "Zero added sugar for the full day",
      so_that: "I prove I can go one day without it",
      status: "lapsed"
    )
  end

  def create_resolved_tutorial_promise(fernando:, title:, conditions_of_satisfaction:, so_that:, status:)
    promise = Promise.new(
      performer: Current.user,
      customer: fernando,
      title: title,
      conditions_of_satisfaction: conditions_of_satisfaction,
      so_that: so_that,
      deadline: 2.days.ago,
      status: "in_progress"
    )
    promise.save!(validate: false)

    promise.versions.create!(
      version_number: 1, actor: Current.user, action: "offered",
      title: promise.title, conditions_of_satisfaction: promise.conditions_of_satisfaction,
      so_that: promise.so_that, deadline: promise.deadline
    )
    promise.versions.create!(
      version_number: 2, actor: fernando, action: "accepted",
      title: promise.title, conditions_of_satisfaction: promise.conditions_of_satisfaction,
      so_that: promise.so_that, deadline: promise.deadline
    )

    case status
    when "satisfied"
      promise.update_column(:status, "satisfied")
    when "lapsed"
      promise.update_column(:status, "lapsed")
    end

    promise
  end
end
