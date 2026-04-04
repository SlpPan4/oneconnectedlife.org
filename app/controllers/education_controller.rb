class EducationController < ApplicationController
  allow_unauthenticated_access except: :videos
  before_action :require_education_module, only: :videos

  def show
  end

  def philosophy
  end

  def vision
  end

  def inspirations
  end

  def poetry
    @poems = Poem.originals.tagged("education").ordered.limit(6)
  end

  def meet
  end

  def resources
  end

  def videos
    @videos = Video.for_module(:education).includes(:participants, :video_modules)
    @videos = @videos.where("videos.title LIKE ?", "%#{params[:search]}%") if params[:search].present?

    @sort = params[:sort].presence_in(%w[date title]) || "date"
    @videos = case @sort
    when "title" then @videos.order(:title)
    else @videos.ordered
    end
  end

  private

  def require_education_module
    unless Current.user&.module_enabled?(:education)
      redirect_to modules_path, alert: "You need to enable Education first."
    end
  end
end
