class RemoveReviewNotesFromAktions < ActiveRecord::Migration[8.1]
  def change
    remove_column :aktions, :review_notes, :text
  end
end
