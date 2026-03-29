class AddFlowValueToAktions < ActiveRecord::Migration[8.1]
  def change
    add_column :aktions, :flow_score, :integer
    add_column :aktions, :flow_notes, :text
    add_column :aktions, :value_score, :integer
    add_column :aktions, :value_notes, :text
  end
end
