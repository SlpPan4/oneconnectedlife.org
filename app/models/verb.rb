class Verb < ApplicationRecord
  belongs_to :parent, class_name: "Verb", optional: true
  belongs_to :user, optional: true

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
