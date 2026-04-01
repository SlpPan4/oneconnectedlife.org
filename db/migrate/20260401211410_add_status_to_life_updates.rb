class AddStatusToLifeUpdates < ActiveRecord::Migration[8.1]
  def change
    add_column :life_updates, :status, :string, default: "draft"
  end
end
