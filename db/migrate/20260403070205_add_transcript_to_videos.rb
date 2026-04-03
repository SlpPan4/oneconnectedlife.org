class AddTranscriptToVideos < ActiveRecord::Migration[8.1]
  def change
    add_column :videos, :transcript, :text
  end
end
