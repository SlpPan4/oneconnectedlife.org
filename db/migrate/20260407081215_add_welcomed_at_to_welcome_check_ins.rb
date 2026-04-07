class AddWelcomedAtToWelcomeCheckIns < ActiveRecord::Migration[8.1]
  def up
    add_column :welcome_check_ins, :welcomed_at, :datetime

    # Backfill: best-effort use updated_at for previously-welcomed rows
    execute <<~SQL
      UPDATE welcome_check_ins
      SET welcomed_at = updated_at
      WHERE welcomed = 1 AND welcomed_at IS NULL
    SQL
  end

  def down
    remove_column :welcome_check_ins, :welcomed_at
  end
end
