class WelcomeResourcesController < ApplicationController
  include RequireModule
  requires_module :welcome

  before_action :set_resource, only: %i[update destroy]

  def create
    @resource = Current.user.welcome_resources.new(resource_params)

    respond_to do |format|
      if @resource.save
        format.turbo_stream {
          render turbo_stream: [
            turbo_stream.append("resource-list", partial: "welcome_resources/resource", locals: { resource: @resource }),
            turbo_stream.replace("resource-form", partial: "welcome_resources/form", locals: { resource: WelcomeResource.new })
          ]
        }
        format.html { redirect_to welcome_below_the_line_path }
      else
        format.turbo_stream {
          render turbo_stream: turbo_stream.replace("resource-form",
            partial: "welcome_resources/form", locals: { resource: @resource }),
            status: :unprocessable_entity
        }
        format.html { redirect_to welcome_below_the_line_path, alert: @resource.errors.full_messages.join(", ") }
      end
    end
  end

  def update
    respond_to do |format|
      if @resource.update(resource_params)
        format.turbo_stream {
          render turbo_stream: turbo_stream.replace(@resource,
            partial: "welcome_resources/resource", locals: { resource: @resource })
        }
        format.html { redirect_to welcome_below_the_line_path }
      else
        format.turbo_stream {
          render turbo_stream: turbo_stream.replace(@resource,
            partial: "welcome_resources/edit", locals: { resource: @resource }),
            status: :unprocessable_entity
        }
        format.html { redirect_to welcome_below_the_line_path, alert: @resource.errors.full_messages.join(", ") }
      end
    end
  end

  def destroy
    @resource.destroy

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove(@resource) }
      format.html { redirect_to welcome_below_the_line_path }
    end
  end

  private

  def set_resource
    @resource = Current.user.welcome_resources.find(params[:id])
  end

  def resource_params
    params.require(:welcome_resource).permit(:title, :url, :body, :kind)
  end
end
