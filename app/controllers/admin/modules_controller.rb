module Admin
  class ModulesController < BaseController
    def index
      @modules = ModuleDefinition.all
    end

    def update_setting
      setting = ModuleSetting.find_or_initialize_by(module_key: params[:id])
      if setting.update(setting_params)
        head :ok
      else
        head :unprocessable_entity
      end
    end

    private

    def setting_params
      params.require(:module_setting).permit(:visibility, :access_type, :name, :description, :color)
    end
  end
end
