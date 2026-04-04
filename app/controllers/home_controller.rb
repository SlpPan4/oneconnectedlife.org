class HomeController < ApplicationController
  allow_unauthenticated_access

  def show
    if authenticated?
      @enabled_modules = Current.user.enabled_modules
      @public_modules = ModuleDefinition.public_modules
      @enabled_keys = Current.user.module_registrations.active.pluck(:module_key).map(&:to_sym)
      @recent_videos = accessible_videos.includes(:participants).ordered.limit(5)
    end
  end

  private

  def accessible_videos
    return Video.none unless Current.user

    participant_id = Current.user.participant&.id
    if Current.user.admin?
      Video
    else
      Video.where(
        "videos.uploader_id = :uid OR videos.id IN (SELECT video_id FROM video_participants WHERE participant_id = :pid)",
        uid: Current.user.id,
        pid: participant_id
      )
    end
  end
end
