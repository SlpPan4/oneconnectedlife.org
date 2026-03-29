class ModulesController < ApplicationController
  allow_unauthenticated_access only: :index

  def index
    @public_modules = ModuleDefinition.public_modules
    @hidden_modules = authenticated? ? ModuleDefinition.all.select(&:hidden?) : []
    @enabled_keys = Current.user&.module_registrations&.active&.pluck(:module_key)&.map(&:to_sym) || []
  end

  def create
    definition = ModuleDefinition.find(params[:module_key])

    case definition.access_type
    when :join
      Current.user.enable_module!(definition.key)
      redirect_to definition.path, notice: "Welcome to #{definition.name}!"
    when :apply
      registration = Current.user.module_registrations.find_or_create_by!(module_key: definition.key.to_s) do |r|
        r.status = "pending"
      end
      redirect_to modules_path, notice: "Your application for #{definition.name} has been submitted."
    else
      redirect_to modules_path, alert: "This module is not available for self-enrollment."
    end
  end

  def destroy
    definition = ModuleDefinition.find(params[:module_key])
    Current.user.disable_module!(definition.key)
    redirect_to modules_path, notice: "You left #{definition.name}."
  end
end
