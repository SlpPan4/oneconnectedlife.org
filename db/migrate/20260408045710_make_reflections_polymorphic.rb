class MakeReflectionsPolymorphic < ActiveRecord::Migration[8.1]
  def up
    add_column :reflections, :reflectable_type, :string
    add_column :reflections, :reflectable_id, :integer
    add_index  :reflections, [:reflectable_type, :reflectable_id],
               name: "index_reflections_on_reflectable"

    # Backfill: existing reflections all point at event_sessions
    execute <<~SQL
      UPDATE reflections
         SET reflectable_type = 'EventSession',
             reflectable_id   = event_session_id
       WHERE event_session_id IS NOT NULL
    SQL
  end

  def down
    remove_index  :reflections, name: "index_reflections_on_reflectable"
    remove_column :reflections, :reflectable_id
    remove_column :reflections, :reflectable_type
  end
end
