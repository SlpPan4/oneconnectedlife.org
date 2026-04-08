class SettingsController < ApplicationController
  CORE_TABS = %w[general profile].freeze

  def show
    @tab = resolve_tab
    @return_to = params[:return_to] || external_referrer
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
      redirect_after_save("general", "Settings updated.")
    else
      @tab = "general"
      render :show, status: :unprocessable_content
    end
  end

  def update_profile
    if Current.user.update(profile_params)
      update_widgets if params[:widgets].present?
      redirect_after_save("profile", "Profile updated.")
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
      redirect_after_save("promise_tracker", "Promise settings updated.")
    else
      @tab = "promise_tracker"
      render :show, status: :unprocessable_content
    end
  end

  def update_action_game
    @action_game_profile = Current.user.action_game_profile!
    if @action_game_profile.update(action_game_params)
      respond_to do |format|
        format.turbo_stream { head :ok }
        format.html { redirect_after_save("action_game", "Action Game settings updated.") }
      end
    else
      @tab = "action_game"
      render :show, status: :unprocessable_content
    end
  end

  def update_connection_games
    @participant = Current.user.participant
    user_ok = Current.user.update(cgames_user_params)
    participant_ok = @participant.nil? || @participant.update(connection_games_params)
    if user_ok && participant_ok
      redirect_after_save("connection_games", "Connection Games settings updated.")
    else
      @tab = "connection_games"
      render :show, status: :unprocessable_content
    end
  end

  def update_module_tab
    redirect_to settings_path(tab: @tab), notice: "Settings updated."
  end

  def redirect_after_save(tab, notice)
    return_to = params[:return_to].presence
    if return_to && return_to.start_with?("/") && !return_to.start_with?("/settings")
      redirect_to return_to, notice: notice
    else
      redirect_to settings_path(tab: tab), notice: notice
    end
  end

  def external_referrer
    ref = request.referer.to_s
    return nil if ref.blank?

    uri = URI.parse(ref)
    return nil unless uri.host == request.host || uri.host.nil?
    return nil if uri.path.start_with?("/settings")

    uri.path
  rescue URI::InvalidURIError
    nil
  end

  def general_params
    params.require(:user).permit(:timezone, :time_format)
  end

  def profile_params
    params.require(:user).permit(:name, :handle, :phone_number)
  end

  def promise_tracker_params
    params.require(:user).permit(:satisfaction_target, :end_of_day_hour)
  end

  def action_game_params
    params.require(:action_game_profile).permit(
      :ticking_frequency, :alerts_volume, :tick_volume
    )
  end

  def connection_games_params
    return {} unless params[:participant].is_a?(ActionController::Parameters)
    params.require(:participant).permit(:working_on)
  end

  def cgames_user_params
    return {} unless params[:user].is_a?(ActionController::Parameters)
    permitted = params.require(:user).permit(:coach_id)
    if permitted[:coach_id].present?
      coach = User.approved_coaches.where.not(id: Current.user.id).find_by(id: permitted[:coach_id])
      permitted[:coach_id] = coach&.id
    end
    permitted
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
