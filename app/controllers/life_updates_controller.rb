class LifeUpdatesController < ApplicationController
  before_action :set_life_update, only: %i[edit update]

  def new
    @life_update = Current.user.life_updates.build
  end

  def create
    @life_update = Current.user.life_updates.build(life_update_params)
    @life_update.published_at = Time.current if params[:publish]

    if @life_update.save
      redirect_to whois_path(handle: Current.user.handle), notice: "Life update created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    @life_update.published_at = Time.current if params[:publish] && !@life_update.published?

    if @life_update.update(life_update_params)
      redirect_to whois_path(handle: Current.user.handle), notice: "Life update saved."
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_life_update
    @life_update = Current.user.life_updates.find(params[:id])
  end

  def life_update_params
    params.require(:life_update).permit(:title, :body, :video_url)
  end
end
