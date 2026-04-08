class PipelineFailureMailer < ApplicationMailer
  default to: "webmaster@oneconnectedlife.org"

  def summary_failed(video)
    @video = video
    @video_url = Rails.application.routes.url_helpers.video_url(video, host: default_host)

    mail(subject: "[OCL] Video ##{video.id} summary failed — #{video.title.to_s.truncate(60)}")
  end

  private

  def default_host
    ENV.fetch("APP_HOST", "oneconnectedlife.org")
  end
end
