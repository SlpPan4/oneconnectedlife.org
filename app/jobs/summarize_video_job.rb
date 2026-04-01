class SummarizeVideoJob < ApplicationJob
  queue_as :default

  def perform(video)
    VideoSummarizerService.new(video).call
  end
end
