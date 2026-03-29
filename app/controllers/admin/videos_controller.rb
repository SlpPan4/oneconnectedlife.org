module Admin
  class VideosController < BaseController
    def index
      @videos = Video.includes(:participants, :video_modules)
      @videos = @videos.for_module(params[:module_key]) if params[:module_key].present?
      @videos = @videos.where("title LIKE ?", "%#{params[:search]}%") if params[:search].present?
      @videos = @videos.ordered
    end

    def show
      @video = Video.find(params[:id])
      @participants = @video.participants.ordered
      @all_participants = Participant.ordered
      @module_keys = ModuleDefinition.keys.map(&:to_s)
    end

    def edit
      @video = Video.find(params[:id])
    end

    def update
      @video = Video.find(params[:id])
      if @video.update(video_params)
        sync_module_keys
        sync_participant_ids
        redirect_to admin_video_path(@video), notice: "Video updated."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @video = Video.find(params[:id])
      @video.destroy
      redirect_to admin_videos_path, notice: "Video deleted."
    end

    private

    def video_params
      params.require(:video).permit(:title, :description, :recorded_on)
    end

    def sync_module_keys
      return unless params[:video][:module_keys]
      desired = params[:video][:module_keys].reject(&:blank?)
      @video.video_modules.where.not(module_key: desired).destroy_all
      desired.each { |key| @video.video_modules.find_or_create_by!(module_key: key) }
    end

    def sync_participant_ids
      return unless params[:video][:participant_ids]
      desired = params[:video][:participant_ids].reject(&:blank?).map(&:to_i)
      @video.video_participants.where.not(participant_id: desired).destroy_all
      desired.each { |pid| @video.video_participants.find_or_create_by!(participant_id: pid) }
    end
  end
end
