class AddPromiseTypeToPromises < ActiveRecord::Migration[8.1]
  def change
    add_column :promises, :promise_type, :string, default: "self", null: false
  end
end
