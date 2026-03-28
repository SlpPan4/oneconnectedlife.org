class AddOnboardingPhaseToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :onboarding_phase, :string
  end
end
