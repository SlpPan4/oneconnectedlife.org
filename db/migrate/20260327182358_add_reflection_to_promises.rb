class AddReflectionToPromises < ActiveRecord::Migration[8.1]
  def change
    add_column :promises, :reflection, :text
    add_column :promises, :learning, :text
  end
end
