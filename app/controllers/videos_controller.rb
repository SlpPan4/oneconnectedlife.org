class VideosController < ApplicationController
  allow_unauthenticated_access

  def index
    @videos = Video.includes(:participants, :video_modules)
    @videos = @videos.for_module(params[:module_key]) if params[:module_key].present?
    @videos = @videos.joins(:video_participants).where(video_participants: { participant_id: params[:participant_id] }) if params[:participant_id].present?
    @videos = @videos.where("videos.title LIKE ?", "%#{params[:search]}%") if params[:search].present?
    @videos = @videos.ordered
    @participants = Participant.joins(:video_participants).distinct.ordered
  end

  def show
    @video = Video.find(params[:id])
    @participants = @video.participants.ordered
  end
end
