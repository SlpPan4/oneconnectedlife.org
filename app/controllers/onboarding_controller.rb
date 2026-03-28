class OnboardingController < ApplicationController
  include RequireModule
  requires_module :promise_tracker
  before_action :redirect_if_onboarded, only: :show

  def show
    @step = (params[:step] || 1).to_i
    @step = 1 if @step < 1 || @step > 2
    @metrics = MetricsCalculator.new(Current.user)
  end

  # Step 1: Save self-estimate and promise definition
  def save_estimate
    Current.user.update!(
      estimated_promise_keeping_rate: params[:estimate].to_i,
      promise_definition: params[:promise_definition]
    )
    redirect_to onboarding_path(step: 2)
  end

  # Step 2 "Let's begin" → start the guided tour on the real app
  def begin_tutorial
    Current.user.update!(onboarding_phase: "create_promise")
    redirect_to new_promise_path
  end

  # Simulate a lapsed promise (can't do this on real UI)
  def simulate_lapse
    fernando = find_fernando!
    return unless fernando

    promise = Promise.new(
      performer: Current.user,
      customer: fernando,
      title: "A promise I let slip",
      conditions_of_satisfaction: "This promise was never fulfilled or renegotiated",
      so_that: "I can see what a lapse looks like",
      deadline: 1.day.from_now,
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
    promise.update_column(:deadline, 1.hour.ago)
    promise.lapse!

    Current.user.update!(onboarding_phase: "complete", onboarding_completed: true)
    redirect_to promises_root_path
  end

  def complete
    Current.user.update!(onboarding_completed: true, onboarding_phase: nil)
    respond_to do |format|
      format.html { redirect_to promises_root_path, notice: "You're all set! Start making promises." }
      format.json { head :ok }
    end
  end

  def exit_tutorial
    Current.user.update!(onboarding_completed: true, onboarding_phase: nil)
    redirect_to promises_root_path, notice: "Tutorial skipped. Click your name in the top right to restart it."
  end

  def restart
    tutorial_promises.destroy_all
    Current.user.update!(onboarding_completed: false, onboarding_phase: "create_promise")
    redirect_to new_promise_path
  end

  def delete_tutorial_promises
    tutorial_promises.destroy_all
    Current.user.update!(onboarding_completed: true, onboarding_phase: nil)
    redirect_to promises_root_path, notice: "Tutorial promises deleted. You're starting fresh!"
  end

  private

  def redirect_if_onboarded
    redirect_to promises_root_path if Current.user.onboarding_completed?
  end

  def find_fernando!
    fernando = Current.user.active_customers.find_by(bot: true)
    unless fernando
      redirect_to onboarding_path, alert: "Fernando Flores not found."
    end
    fernando
  end

  def tutorial_promises
    Current.user.promises_as_performer
      .joins(:customer)
      .where(users: { bot: true })
      .order(:created_at)
  end
end
