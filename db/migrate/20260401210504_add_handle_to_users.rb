class AddHandleToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :handle, :string
    add_index :users, :handle, unique: true

    # Backfill existing users with firstname-lastinitial
    User.reset_column_information
    taken = Set.new
    User.find_each do |user|
      parts = user.name.to_s.strip.split
      base = if parts.length > 1
        "#{parts.first}-#{parts.last[0]}".downcase.gsub(/[^a-z0-9-]/, "")
      else
        parts.first.to_s.downcase.gsub(/[^a-z0-9-]/, "")
      end
      base = "user" if base.blank?

      candidate = base
      n = 2
      while taken.include?(candidate)
        candidate = "#{base}#{n}"
        n += 1
      end
      taken.add(candidate)
      user.update_column(:handle, candidate)
    end
  end

  def down
    remove_column :users, :handle
  end
end
