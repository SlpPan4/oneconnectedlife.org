class AddTeamIdToVerbs < ActiveRecord::Migration[8.1]
  def change
    add_reference :verbs, :action_team, null: true, foreign_key: true
  end
end
