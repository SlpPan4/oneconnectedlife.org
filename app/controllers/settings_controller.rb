class SettingsController < ApplicationController
  CORE_TABS = %w[general profile].freeze

  def show
    @tab = resolve_tab
    load_tab_data
  end

  def update
    @tab = resolve_tab

    case @tab
    when "general"
      update_general
    when "profile"
      update_profile
    when "toggle_visibility"
      toggle_visibility
    when "promise_tracker"
      update_promise_tracker
    when "action_game"
      update_action_game
    when "connection_games"
      update_connection_games
    else
      update_module_tab
    end
  end

  private

  def resolve_tab
    requested = params[:tab].to_s
    return requested if requested == "toggle_visibility"
    available_tabs.include?(requested) ? requested : "general"
  end

  def available_tabs
    CORE_TABS + module_tab_keys
  end

  def module_tab_keys
    if Current.user.admin?
      ModuleDefinition.keys.map(&:to_s)
    else
      Current.user.module_registrations.active.pluck(:module_key)
    end
  end

  def load_tab_data
    case @tab
    when "profile"
      @available_widgets = ProfileWidget::AVAILABLE_WIDGETS
      @widgets = Current.user.profile_widgets.index_by(&:widget_key)
    when "action_game"
      @action_game_profile = Current.user.action_game_profile!
    when "connection_games"
      @participant = Current.user.participant
    end
  end

  def update_general
    if Current.user.update(general_params)
      redirect_to settings_path(tab: "general"), notice: "Settings updated."
    else
      @tab = "general"
      render :show, status: :unprocessable_content
    end
  end

  def update_profile
    if Current.user.update(profile_params)
      update_widgets if params[:widgets].present?
      redirect_to settings_path(tab: "profile"), notice: "Profile updated."
    else
      @tab = "profile"
      load_tab_data
      render :show, status: :unprocessable_content
    end
  end

  def toggle_visibility
    key = params[:module_key].to_s
    registration = Current.user.module_registrations.active.find_by(module_key: key)
    return_tab = params[:return_tab].presence || "general"

    if registration && !registration.definition.always_display?
      registration.update!(visible: !registration.visible?)
    end

    redirect_to settings_path(tab: return_tab)
  end

  def update_promise_tracker
    if Current.user.update(promise_tracker_params)
      redirect_to settings_path(tab: "promise_tracker"), notice: "Promise settings updated."
    else
      @tab = "promise_tracker"
      render :show, status: :unprocessable_content
    end
  end

  def update_action_game
    @action_game_profile = Current.user.action_game_profile!
    if @action_game_profile.update(action_game_params)
      redirect_to settings_path(tab: "action_game"), notice: "Action Game settings updated."
    else
      @tab = "action_game"
      render :show, status: :unprocessable_content
    end
  end

  def update_connection_games
    @participant = Current.user.participant
    if @participant&.update(connection_games_params)
      redirect_to settings_path(tab: "connection_games"), notice: "Connection Games settings updated."
    else
      @tab = "connection_games"
      render :show, status: :unprocessable_content
    end
  end

  def update_module_tab
    redirect_to settings_path(tab: @tab), notice: "Settings updated."
  end

  def general_params
    params.require(:user).permit(:timezone)
  end

  def profile_params
    params.require(:user).permit(:name, :handle, :phone_number)
  end

  def promise_tracker_params
    params.require(:user).permit(:satisfaction_target, :end_of_day_hour)
  end

  def action_game_params
    params.require(:action_game_profile).permit(
      :commit_length, :ticking_frequency, :alerts_volume, :tick_volume,
      :integrity_level, :allow_late_commit
    )
  end

  def connection_games_params
    params.require(:participant).permit(:working_on)
  end

  def update_widgets
    widget_params = params.permit(widgets: {})
    ProfileWidget::AVAILABLE_WIDGETS.each_key do |key|
      key_s = key.to_s
      widget = Current.user.profile_widgets.find_or_initialize_by(widget_key: key_s)
      widget.enabled = widget_params.dig(:widgets, key_s) == "1"
      widget.position ||= ProfileWidget::AVAILABLE_WIDGETS.keys.index(key)
      widget.save!
    end
  end
end
