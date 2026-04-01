class SettingsController < ApplicationController
  def show
  end

  def update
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
end
