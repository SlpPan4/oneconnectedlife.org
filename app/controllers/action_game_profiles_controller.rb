class ActionGameProfilesController < ApplicationController
  include RequireModule
  requires_module :action_game

  def update
    @profile = Current.user.action_game_profile!
    if @profile.update(profile_params)
      redirect_to actions_root_path, notice: "Settings saved."
    else
      redirect_to actions_root_path, alert: "Could not save settings."
    end
  end

  private

  def profile_params
    params.require(:action_game_profile).permit(:commit_length, :ticking_frequency, :bell_volume, :tick_volume, :warning_volume)
  end
end
