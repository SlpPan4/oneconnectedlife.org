require "rails_helper"

RSpec.describe VideoSummarizerService do
  let(:video) { create(:video, title: "Test Video") }

  describe "#call" do
    let(:transcript) { "[0:00] Hello world\n[1:00] This is a test video\n[2:00] Goodbye" }
    let(:ai_response_text) do
      <<~TEXT
        TLDR:
        A short test video demonstrating basic concepts.

        SUMMARY:
        This video covers a simple greeting and farewell. The speaker introduces themselves at the start and wraps up quickly.

        CHAPTERS:
        0:00 Intro
        1:00 Main content
        2:00 Outro
      TEXT
    end

    before do
      allow_any_instance_of(described_class).to receive(:fetch_transcript).and_return(transcript)

      mock_content = double("Content", text: ai_response_text)
      mock_response = double("Response", content: [ mock_content ])
      mock_messages = double("Messages")
      allow(mock_messages).to receive(:create).and_return(mock_response)
      mock_client = double("Anthropic::Client", messages: mock_messages)
      allow(Anthropic::Client).to receive(:new).and_return(mock_client)
    end

    it "sets status to processing, then published" do
      expect { described_class.new(video).call }
        .to change { video.reload.status }.from("draft").to("published")
    end

    it "saves tldr, summary, and chapters" do
      described_class.new(video).call
      video.reload

      expect(video.tldr).to eq("A short test video demonstrating basic concepts.")
      expect(video.summary).to include("simple greeting")
      expect(video.chapters).to include("0:00 Intro")
    end

    it "saves the transcript to the video" do
      described_class.new(video).call
      video.reload

      expect(video.transcript).to eq(transcript)
    end

    context "when no transcript is available" do
      before do
        allow_any_instance_of(described_class).to receive(:fetch_transcript).and_return(nil)
      end

      it "sets status to awaiting_transcript without summary" do
        described_class.new(video).call

        video.reload
        expect(video.status).to eq("awaiting_transcript")
        expect(video.tldr).to be_nil
        expect(video.summary).to be_nil
      end
    end
  end
end
