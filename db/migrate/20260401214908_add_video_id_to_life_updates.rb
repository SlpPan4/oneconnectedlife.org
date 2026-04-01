class AddVideoIdToLifeUpdates < ActiveRecord::Migration[8.1]
  def change
    add_reference :life_updates, :video, foreign_key: true
  end
end
