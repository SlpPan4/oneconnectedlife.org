class AddEventFieldsToParticipants < ActiveRecord::Migration[8.0]
  def change
    add_column :participants, :email, :string
    add_column :participants, :phone, :string
    add_column :participants, :ticket_tailor_order_id, :string
    add_column :participants, :hipsy_order_id, :string
    add_column :participants, :status, :string, default: "drop_in", null: false
    add_column :participants, :working_on, :text

    add_index :participants, :email
  end
end
