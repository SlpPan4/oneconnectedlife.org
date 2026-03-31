class SmsDeliveryService
  def initialize(to:, body:, channel: :sms)
    @to = channel == :whatsapp ? "whatsapp:#{to}" : to
    @body = body
    @from = channel == :whatsapp ? "whatsapp:#{from_number}" : from_number
  end

  def deliver
    client.messages.create(
      from: @from,
      to: @to,
      body: @body
    )
  end

  private

  def client
    @client ||= Twilio::REST::Client.new(
      ENV.fetch("TWILIO_ACCOUNT_SID"),
      ENV.fetch("TWILIO_AUTH_TOKEN")
    )
  end

  def from_number
    ENV.fetch("TWILIO_PHONE_NUMBER")
  end
end
