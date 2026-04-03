class SettingsController < ApplicationController
  def show
    @module_registrations = Current.user.module_registrations.active.order(:module_key)
  end

  def update
    update_module_visibility if params[:module_visibility].present?

    if Current.user.update(settings_params)
      redirect_to settings_path, notice: "Settings updated."
    else
      render :show, status: :unprocessable_content
    end
  end

  private

  def settings_params
    params.require(:user).permit(:name, :handle, :timezone, :end_of_day_hour, :satisfaction_target, :phone_number)
  end

  def update_module_visibility
    active_keys = Current.user.module_registrations.active.pluck(:module_key)
    active_keys.each do |key|
      definition = ModuleDefinition.find(key)
      next if definition.always_display?

      visible = params[:module_visibility][key] == "1"
      Current.user.module_registrations.where(module_key: key).update_all(visible: visible)
    end
  end
end
