module SettingsHelper
  def settings_return_to_field
    return unless @return_to.present?
    tag.input(type: "hidden", name: "return_to", value: @return_to)
  end

  def settings_module_tabs
    registrations = Current.user.module_registrations.active.index_by(&:module_key)

    keys = registrations.keys.map(&:to_sym)

    keys.map do |key|
      definition = ModuleDefinition.find(key)
      {
        key: key.to_s,
        name: definition.name,
        category: definition.category,
        color: definition.color,
        registration: registrations[key.to_s]
      }
    end
  end
end
