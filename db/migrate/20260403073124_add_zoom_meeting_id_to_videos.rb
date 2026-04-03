class AddZoomMeetingIdToVideos < ActiveRecord::Migration[8.1]
  def change
    add_column :videos, :zoom_meeting_id, :string
  end
end
