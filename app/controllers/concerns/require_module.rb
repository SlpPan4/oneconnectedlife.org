module RequireModule
  extend ActiveSupport::Concern

  class_methods do
    def requires_module(key)
      before_action do
        unless Current.user&.module_enabled?(key)
          redirect_to modules_path, alert: "You need to enable #{ModuleDefinition.find(key).name} first."
        end
      end
    end
  end
end
