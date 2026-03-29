# This migration was created on the education branch.
# The tables already exist in the shared SQLite DB.
class CreateVideosAndParticipants < ActiveRecord::Migration[8.1]
  def change
    # no-op: tables already created
  end
end
