class WelcomeStrategiesController < ApplicationController
  include RequireModule
  requires_module :welcome

  def create
    key = params[:strategy_key].presence || "custom_#{SecureRandom.hex(4)}"
    strategy = Current.user.welcome_strategies.find_or_initialize_by(strategy_key: key)
    strategy.category = params[:category]
    strategy.custom_text = params[:custom_text]
    strategy.position = Current.user.welcome_strategies.count

    respond_to do |format|
      if strategy.save
        format.turbo_stream {
          render turbo_stream: turbo_stream.replace("strategy-list",
            partial: "welcome_profiles/strategy_list",
            locals: { strategies: Current.user.welcome_strategies.ordered, catalog: WelcomeStrategy::CATALOG })
        }
        format.html { redirect_to edit_welcome_profile_path }
      else
        format.html { redirect_to edit_welcome_profile_path, alert: strategy.errors.full_messages.join(", ") }
      end
    end
  end

  def destroy
    strategy = Current.user.welcome_strategies.find(params[:id])
    strategy.destroy

    respond_to do |format|
      format.turbo_stream {
        render turbo_stream: turbo_stream.replace("strategy-list",
          partial: "welcome_profiles/strategy_list",
          locals: { strategies: Current.user.welcome_strategies.ordered, catalog: WelcomeStrategy::CATALOG })
      }
      format.html { redirect_to edit_welcome_profile_path }
    end
  end
end
