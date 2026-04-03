class VideosController < ApplicationController
  before_action :set_video, only: %i[show edit update]
  before_action :authorize_video, only: %i[show edit update]

  def mine
    @videos = Current.user.videos.ordered
  end

  def index
    @videos = accessible_videos.includes(:participants, :video_modules)
    @videos = @videos.for_module(params[:module_key]) if params[:module_key].present?
    @videos = @videos.joins(:video_participants).where(video_participants: { participant_id: params[:participant_id] }) if params[:participant_id].present?
    @videos = @videos.where("videos.title LIKE :q OR videos.transcript LIKE :q", q: "%#{params[:q]}%") if params[:q].present?
    @videos = @videos.ordered
    @module_keys = VideoModule.distinct.pluck(:module_key)
    @all_participants = Participant.joins(:video_participants).distinct.ordered
  end

  def show
    @participants = @video.participants.ordered
  end

  def new
    @video = Video.new
  end

  def create
    youtube_id = Video.extract_youtube_id(params[:video][:youtube_url])

    if youtube_id.blank?
      @video = Video.new
      @video.errors.add(:base, "Please enter a valid YouTube URL")
      return render :new, status: :unprocessable_content
    end

    @video = Video.find_or_initialize_by(youtube_id: youtube_id)
    @video.uploader ||= Current.user
    @video.title = fetch_youtube_title(youtube_id) || "Untitled Video"
    @video.status = "draft"

    if @video.save
      if params[:summarize] == "1"
        @video.update!(status: "processing")
        SummarizeVideoJob.perform_later(@video)
      end
      redirect_to @video, notice: @video.processing? ? "Video added. Summarizing..." : "Video added."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @video.update(video_params)
      if params[:summarize] == "1"
        @video.update!(status: "processing")
        SummarizeVideoJob.perform_later(@video)
        redirect_to @video, notice: "Summarizing..."
      else
        redirect_to @video, notice: "Video updated."
      end
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_video
    @video = Video.find(params[:id])
  end

  def authorize_video
    return if Current.user&.admin?
    return if @video.uploader == Current.user
    return if Current.user&.participant && @video.video_participants.exists?(participant: Current.user.participant)

    raise ActiveRecord::RecordNotFound
  end

  def accessible_videos
    return Video if Current.user&.admin?

    participant_id = Current.user&.participant&.id
    Video.where(
      "videos.uploader_id = :uid OR videos.id IN (SELECT video_id FROM video_participants WHERE participant_id = :pid)",
      uid: Current.user.id,
      pid: participant_id
    )
  end

  def video_params
    params.require(:video).permit(:title, :description)
  end

  def fetch_youtube_title(youtube_id)
    require "net/http"
    require "json"

    url = "https://www.youtube.com/oembed?url=https://www.youtube.com/watch?v=#{youtube_id}&format=json"
    response = Net::HTTP.get_response(URI(url))

    if response.is_a?(Net::HTTPSuccess)
      JSON.parse(response.body)["title"]
    end
  rescue StandardError => e
    Rails.logger.error("Failed to fetch YouTube title: #{e.message}")
    nil
  end
end
