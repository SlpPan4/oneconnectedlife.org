class AddAiFieldsToVideos < ActiveRecord::Migration[8.1]
  def change
    add_reference :videos, :uploader, foreign_key: { to_table: :users }
    add_column :videos, :tldr, :string
    add_column :videos, :summary, :text
    add_column :videos, :chapters, :text
  end
end
