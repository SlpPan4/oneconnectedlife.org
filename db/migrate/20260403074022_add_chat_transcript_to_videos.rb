class AddChatTranscriptToVideos < ActiveRecord::Migration[8.1]
  def change
    add_column :videos, :chat_transcript, :text
  end
end
