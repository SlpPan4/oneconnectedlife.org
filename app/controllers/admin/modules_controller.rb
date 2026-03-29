module Admin
  class ModulesController < BaseController
    def index
      @modules = ModuleDefinition.all
    end
  end
end
