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
        format.html { redirect_to action_game_profile_path, notice: "Settings saved." }
      end
    else
      respond_to do |format|
        format.turbo_stream { head :unprocessable_entity }
        format.html { render :show, status: :unprocessable_entity }
      end
    end
  end

  private

  def profile_params
    params.require(:action_game_profile).permit(
      :commit_length, :ticking_frequency, :bell_volume, :tick_volume,
      :warning_volume, :integrity_level, :allow_late_commit
    )
  end
end
