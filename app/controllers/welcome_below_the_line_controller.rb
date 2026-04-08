class WelcomeBelowTheLineController < ApplicationController
  include RequireModule
  requires_module :welcome

  def show
    @strategies = Current.user.welcome_strategies.ordered
    @catalog = WelcomeStrategy::CATALOG
    @resources = Current.user.welcome_resources.ordered
    @resource = WelcomeResource.new
  end
end
