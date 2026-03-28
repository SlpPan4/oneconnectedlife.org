class AddTitleToPromises < ActiveRecord::Migration[8.1]
  def change
    add_column :promises, :title, :string, null: false
    add_column :promise_versions, :title, :string
  end
end
