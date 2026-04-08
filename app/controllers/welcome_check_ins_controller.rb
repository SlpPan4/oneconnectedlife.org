class WelcomeCheckInsController < ApplicationController
  skip_before_action :require_authentication
  before_action :resume_session_if_present
  before_action :set_check_in

  def show
    if @check_in.welcomed?
      @completed = true
    end
  end

  def update
    @check_in.assign_attributes(check_in_params)
    @check_in.responded_at ||= Time.current if any_response_data?

    if params[:step] == "welcomed"
      @check_in.welcomed = true
      @check_in.welcomed_at ||= Time.current
      maybe_show_strategy
      @show_below_the_line_link = below_the_line?
    end

    @check_in.save!

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to welcome_check_in_path(token: @check_in.token) }
    end
  end

  private

  def resume_session_if_present
    resume_session
  end

  def set_check_in
    @check_in = WelcomeCheckIn.find_by!(token: params[:token])
    @user = @check_in.user
  end

  def check_in_params
    params.permit(:score, :description)
  end

  def any_response_data?
    params[:score].present? || params[:description].present? || params[:step] == "welcomed"
  end

  def maybe_show_strategy
    return unless below_the_line?

    strategies = @user.welcome_strategies.ordered
    return if strategies.empty?

    strategy = strategies.sample
    @check_in.strategy_shown = strategy.label
    @strategy = strategy
  end

  def below_the_line?
    @check_in.score.present? && @check_in.score <= -2
  end
end
