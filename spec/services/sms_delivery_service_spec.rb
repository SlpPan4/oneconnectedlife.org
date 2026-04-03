require "rails_helper"

RSpec.describe SmsDeliveryService do
  let(:twilio_client) { instance_double(Twilio::REST::Client) }
  let(:messages) { instance_double(Twilio::REST::Api::V2010::AccountContext::MessageList) }

  before do
    allow(Twilio::REST::Client).to receive(:new).and_return(twilio_client)
    allow(twilio_client).to receive(:messages).and_return(messages)
    allow(messages).to receive(:create)

    ENV["TWILIO_ACCOUNT_SID"] = "test_sid"
    ENV["TWILIO_AUTH_TOKEN"] = "test_token"
    ENV["TWILIO_PHONE_NUMBER"] = "+15551234567"
    ENV["TWILIO_WHATSAPP_NUMBER"] = "+15551234567"
  end

  describe "#deliver" do
    it "sends an SMS via Twilio" do
      service = described_class.new(to: "+31612345678", body: "Hello", channel: :sms)
      service.deliver

      expect(messages).to have_received(:create).with(
        from: "+15551234567",
        to: "+31612345678",
        body: "Hello"
      )
    end

    it "sends a WhatsApp message with whatsapp: prefix" do
      service = described_class.new(to: "+31612345678", body: "Hello", channel: :whatsapp)
      service.deliver

      expect(messages).to have_received(:create).with(
        from: "whatsapp:+15551234567",
        to: "whatsapp:+31612345678",
        body: "Hello"
      )
    end
  end
end
