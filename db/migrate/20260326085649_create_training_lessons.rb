class CreateTrainingLessons < ActiveRecord::Migration[8.1]
  def change
    create_table :training_lessons do |t|
      t.string :title
      t.string :slug
      t.text :body
      t.string :video_url
      t.integer :position, default: 0, null: false
      t.boolean :published, default: false, null: false
      t.boolean :free, default: false, null: false

      t.timestamps
    end
    add_index :training_lessons, :slug, unique: true
  end
end
