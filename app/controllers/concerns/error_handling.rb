module ErrorHandling
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from PromiseStateMachine::InvalidTransition, with: :invalid_transition
    rescue_from PromiseService::AuthorizationError, with: :unauthorized_action
  end

  private

  def not_found
    respond_to do |format|
      format.html { render "errors/not_found", status: :not_found, layout: "application" }
      format.any { head :not_found }
    end
  end

  def invalid_transition(exception)
    redirect_back fallback_location: root_path, alert: exception.message
  end

  def unauthorized_action(exception)
    redirect_back fallback_location: root_path, alert: exception.message
  end
end
