class ZoomWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  allow_unauthenticated_access

  def create
    # Zoom URL validation challenge (sent during app setup)
    if params[:event] == "endpoint.url_validation"
      plain_token = params.dig(:payload, :plainToken)
      encrypted_token = OpenSSL::HMAC.hexdigest("SHA256", webhook_secret, plain_token)
      return render json: { plainToken: plain_token, encryptedToken: encrypted_token }
    end

    # Verify webhook signature
    unless valid_signature?(request)
      return head :unauthorized
    end

    # Handle recording.completed event
    if params[:event] == "recording.completed"
      recording_data = params.dig(:payload, :object)

      if recording_data.present?
        meeting_id = recording_data[:id]&.to_s
        download_token = params[:download_token]
        ZoomToYoutubeJob.perform_later(
          meeting_id: meeting_id,
          recording_data: recording_data.to_unsafe_h,
          download_token: download_token
        )
        Rails.logger.info("[ZoomWebhook] Enqueued pipeline for meeting #{meeting_id}")
      end
    end

    head :ok
  end

  private

  def webhook_secret
    ENV.fetch("ZOOM_WEBHOOK_SECRET_TOKEN")
  end

  def valid_signature?(request)
    timestamp = request.headers["x-zm-request-timestamp"]
    signature = request.headers["x-zm-signature"]
    return false unless timestamp.present? && signature.present?

    body = request.body.read
    request.body.rewind

    message = "v0:#{timestamp}:#{body}"
    expected = "v0=" + OpenSSL::HMAC.hexdigest("SHA256", webhook_secret, message)

    ActiveSupport::SecurityUtils.secure_compare(expected, signature)
  end
end
