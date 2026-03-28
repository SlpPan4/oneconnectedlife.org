module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    before_action :set_user_timezone
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private
    def authenticated?
      resume_session
    end

    def require_authentication
      resume_session || request_authentication
      redirect_to_onboarding if needs_onboarding?
    end

    def needs_onboarding?
      Current.user &&
        Current.user.module_enabled?(:promise_tracker) &&
        !Current.user.onboarding_completed? &&
        !Current.user.onboarding_phase.present? &&
        !onboarding_request?
    end

    def onboarding_request?
      request.path.start_with?("/onboarding") || request.path == "/session" || request.path == "/registration" || request.path == "/" || request.path.start_with?("/modules")
    end

    def redirect_to_onboarding
      redirect_to onboarding_path
    end

    def resume_session
      Current.session ||= find_session_by_cookie
    end

    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    end

    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to new_session_path
    end

    def after_authentication_url
      session.delete(:return_to_after_authenticating) || (Current.user&.admin? ? admin_promises_url : root_url)
    end

    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end

    def set_user_timezone
      Time.zone = Current.user&.timezone || "UTC"
    end
end
