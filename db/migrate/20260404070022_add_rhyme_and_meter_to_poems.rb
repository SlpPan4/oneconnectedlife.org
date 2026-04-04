class AddRhymeAndMeterToPoems < ActiveRecord::Migration[8.1]
  def change
    add_column :poems, :rhyme_and_meter, :string
  end
end
