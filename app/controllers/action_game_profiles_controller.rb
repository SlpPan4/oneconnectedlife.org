class ActionGameProfilesController < ApplicationController
  include RequireModule
  requires_module :action_game

  def show
    @profile = Current.user.action_game_profile!
  end

  def update
    @profile = Current.user.action_game_profile!
    if @profile.update(profile_params)
      respond_to do |format|
        format.turbo_stream { head :ok }
        format.html { redirect_back fallback_location: actions_root_path, notice: "Settings saved." }
      end
    else
      respond_to do |format|
        format.turbo_stream { head :unprocessable_entity }
        format.html { redirect_back fallback_location: actions_root_path, alert: "Could not save settings." }
      end
    end
  end

  private

  def profile_params
    params.require(:action_game_profile).permit(
      :commit_length, :ticking_frequency, :alerts_volume, :tick_volume,
      :integrity_level, :allow_late_commit, :break_music_enabled
    )
  end
end
