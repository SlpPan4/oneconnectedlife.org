module Admin
  class ModuleRegistrationsController < BaseController
    def index
      @registrations = ModuleRegistration.includes(:user).order(created_at: :desc)
      @pending = @registrations.pending
      @active = @registrations.active
    end

    def update
      registration = ModuleRegistration.find(params[:id])
      registration.update!(status: params[:status], enabled_at: Time.current)
      redirect_to admin_module_registrations_path, notice: "#{registration.user.name}'s #{registration.definition.name} registration updated."
    end
  end
end
