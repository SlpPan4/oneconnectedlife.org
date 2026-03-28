class PromisesController < ApplicationController
  include RequireModule
  include OnboardingProgression
  requires_module :promise_tracker
  before_action :set_promise, only: %i[show accept decline fulfill report confirm renegotiate propose_renegotiation confirm_renegotiation withdraw_renegotiation cancel propose_cancellation confirm_cancellation reject_cancellation revoke_satisfaction]

  def index
    @promises = current_user_promises.order(created_at: :desc)
  end

  def show
    @versions = @promise.versions.includes(:actor).order(:version_number)
  end

  def new
    @promise = Promise.new
    @customers = Current.user.active_customers
  end

  def create
    customer = Current.user.active_customers.find_by(id: params[:promise][:customer_id])
    unless customer
      @promise = Promise.new(promise_params)
      @customers = Current.user.active_customers
      flash.now[:alert] = "Please select a valid customer."
      render :new, status: :unprocessable_content
      return
    end

    @promise = PromiseService.create(
      performer: Current.user,
      customer: customer,
      params: promise_params
    )

    if @promise.persisted?
      advance_onboarding(@promise)
      redirect_path = onboarding_redirect_after_create(@promise)
      redirect_to redirect_path || @promise, notice: "Promise created."
    else
      @customers = Current.user.active_customers
      render :new, status: :unprocessable_content
    end
  end

  def accept
    PromiseService.accept(promise: @promise, actor: Current.user)
    redirect_to @promise, notice: "Promise accepted."
  end

  def decline
    PromiseService.decline(promise: @promise, actor: Current.user, note: params[:note])
    redirect_to @promise, notice: "Promise declined."
  end

  def fulfill
    PromiseService.fulfill(promise: @promise, actor: Current.user, note: params[:note])
    advance_onboarding(@promise)
    redirect_path = onboarding_redirect_after_action(@promise)
    redirect_to redirect_path || @promise, notice: redirect_path ? "Promise fulfilled! Let's make another." : "Marked as fulfilled. Awaiting customer confirmation."
  end

  def report
    PromiseService.report(promise: @promise, actor: Current.user, note: params[:note])
    advance_onboarding(@promise)
    redirect_to @promise, notice: "Status update sent."
  end

  def confirm
    satisfied = params[:satisfied] == "true"
    PromiseService.confirm(promise: @promise, actor: Current.user, satisfied: satisfied, note: params[:note])
    if satisfied
      redirect_to @promise, notice: "Confirmed satisfied."
    else
      redirect_to @promise, notice: "Marked not satisfied. Promise is active again."
    end
  end

  def renegotiate
    unless @promise.status.in?(%w[in_progress renegotiating])
      redirect_to @promise, alert: "Cannot renegotiate this promise."
    end
  end

  def propose_renegotiation
    # If already renegotiating (editing), withdraw first
    @promise.withdraw_renegotiation!(actor: Current.user) if @promise.status == "renegotiating"

    PromiseService.propose_renegotiation(
      promise: @promise,
      actor: Current.user,
      new_title: params[:title],
      new_conditions: params[:conditions_of_satisfaction],
      new_so_that: params[:so_that],
      new_deadline: params[:deadline],
      note: params[:note]
    )
    advance_onboarding(@promise)
    redirect_path = onboarding_redirect_after_action(@promise)
    redirect_to redirect_path || @promise, notice: redirect_path ? "Renegotiation confirmed!" : "Renegotiation proposed."
  end

  def withdraw_renegotiation
    @promise.withdraw_renegotiation!(actor: Current.user)
    redirect_to @promise, notice: "Renegotiation withdrawn."
  end

  def confirm_renegotiation
    PromiseService.confirm_renegotiation(promise: @promise, actor: Current.user)
    redirect_to @promise, notice: "Renegotiation confirmed. Terms updated."
  end

  def cancel
  end

  def propose_cancellation
    PromiseService.propose_cancellation(promise: @promise, actor: Current.user, note: params[:note])
    redirect_to @promise, notice: "Cancellation proposed."
  end

  def confirm_cancellation
    PromiseService.confirm_cancellation(promise: @promise, actor: Current.user)
    redirect_to @promise, notice: "Promise cancelled by mutual agreement."
  end

  def reject_cancellation
    PromiseService.reject_cancellation(promise: @promise, actor: Current.user, note: params[:note])
    redirect_to @promise, notice: "Cancellation rejected. Promise is active again."
  end

  def revoke_satisfaction
    @promise.revoke_satisfaction!(actor: Current.user)
    redirect_to @promise, notice: "Promise is active again."
  end

  private

  def set_promise
    @promise = current_user_promises.find(params[:id])
  end

  def current_user_promises
    Promise.where("performer_id = ? OR customer_id = ?", Current.user.id, Current.user.id)
  end

  def promise_params
    params.require(:promise).permit(:title, :conditions_of_satisfaction, :so_that, :deadline, :customer_id, :promise_type)
  end
end
