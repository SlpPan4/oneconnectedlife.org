class CreateLifeUpdates < ActiveRecord::Migration[8.1]
  def change
    create_table :life_updates do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.text :body
      t.string :video_url
      t.datetime :published_at

      t.timestamps
    end
  end
end
