class AddPromiseDefinitionToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :promise_definition, :text
  end
end
