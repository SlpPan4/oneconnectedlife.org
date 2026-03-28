class HomeController < ApplicationController
  allow_unauthenticated_access

  def show
    if authenticated?
      @enabled_modules = Current.user.enabled_modules
      @public_modules = ModuleDefinition.public_modules
      @enabled_keys = Current.user.module_registrations.active.pluck(:module_key).map(&:to_sym)
    end
  end
end
