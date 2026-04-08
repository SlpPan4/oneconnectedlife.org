# == Schema Information
#
# Table name: verbs
#
#  id             :integer          not null, primary key
#  name           :string           not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  action_team_id :integer
#  parent_id      :integer
#  user_id        :integer
#
# Indexes
#
#  index_verbs_on_action_team_id      (action_team_id)
#  index_verbs_on_name_and_parent_id  (name,parent_id) UNIQUE
#  index_verbs_on_parent_id           (parent_id)
#  index_verbs_on_user_id             (user_id)
#
# Foreign Keys
#
#  action_team_id  (action_team_id => action_teams.id)
#  parent_id       (parent_id => verbs.id)
#  user_id         (user_id => users.id)
#
class Verb < ApplicationRecord
  belongs_to :parent, class_name: "Verb", optional: true
  belongs_to :user, optional: true
  belongs_to :action_team, optional: true
  alias_attribute :team_id, :action_team_id
  alias_method :team, :action_team

  has_many :children, class_name: "Verb", foreign_key: :parent_id
  has_many :aktions

  validates :name, presence: true, uniqueness: { scope: :parent_id }

  scope :roots, -> { where(parent_id: nil) }
  scope :system_verbs, -> { where(user_id: nil) }
  scope :for_user, ->(user) { where(user_id: [ nil, user.id ]) }

  def display_name
    parent ? "#{parent.name}/#{name}" : name
  end
end
