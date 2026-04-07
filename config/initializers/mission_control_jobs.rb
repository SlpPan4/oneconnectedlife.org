# Mission Control – Jobs configuration.
#
# By default the engine extends our ApplicationController, which inherits
# Authentication. That concern's redirect helpers don't work inside the engine's
# routing context (URL helpers leak `server_id`), so we replace its
# require_authentication with a simple admin gate.
#
# We also disable the gem's built-in HTTP basic auth — we use real sessions.

MissionControl::Jobs.http_basic_auth_enabled = false

Rails.application.config.to_prepare do
  MissionControl::Jobs::ApplicationController.class_eval do
    skip_before_action :require_authentication, raise: false
    before_action :require_admin_for_jobs_dashboard

    private

    def require_admin_for_jobs_dashboard
      Current.session ||= Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]

      if Current.user.nil?
        redirect_to "/session/new", alert: "Please sign in."
      elsif !Current.user.admin?
        redirect_to "/", alert: "Not authorized."
      end
    end
  end
end
