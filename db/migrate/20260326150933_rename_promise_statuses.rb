class RenamePromiseStatuses < ActiveRecord::Migration[8.1]
  def up
    execute "UPDATE promises SET status = 'acceptance_pending' WHERE status = 'offered'"
    execute "UPDATE promises SET status = 'in_progress' WHERE status = 'active'"
    change_column_default :promises, :status, "acceptance_pending"
  end

  def down
    execute "UPDATE promises SET status = 'offered' WHERE status = 'acceptance_pending'"
    execute "UPDATE promises SET status = 'active' WHERE status = 'in_progress'"
    change_column_default :promises, :status, "offered"
  end
end
