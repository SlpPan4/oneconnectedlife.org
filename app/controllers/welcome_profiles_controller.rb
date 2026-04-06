class WelcomeProfilesController < ApplicationController
  include RequireModule
  requires_module :welcome

  def edit
    @profile = Current.user.welcome_profile || Current.user.build_welcome_profile
    @strategies = Current.user.welcome_strategies.ordered
    @catalog = WelcomeStrategy::CATALOG
  end

  def update
    @profile = Current.user.welcome_profile || Current.user.build_welcome_profile
    @profile.assign_attributes(profile_params)

    if @profile.save
      redirect_to welcome_root_path, notice: "Profile updated."
    else
      @strategies = Current.user.welcome_strategies.ordered
      @catalog = WelcomeStrategy::CATALOG
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:welcome_profile).permit(:check_ins_per_day, :quiet_start, :quiet_end, :active)
  end
end
