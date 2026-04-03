# == Schema Information
#
# Table name: module_registrations
#
#  id         :integer          not null, primary key
#  enabled_at :datetime         not null
#  module_key :string           not null
#  status     :string           default("active"), not null
#  visible    :boolean          default(TRUE), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_module_registrations_on_user_id                 (user_id)
#  index_module_registrations_on_user_id_and_module_key  (user_id,module_key) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class ModuleRegistration < ApplicationRecord
  belongs_to :user

  validates :module_key, presence: true,
    inclusion: { in: ->(_) { ModuleDefinition.keys.map(&:to_s) } },
    uniqueness: { scope: :user_id }
  validates :enabled_at, presence: true
  validates :status, presence: true, inclusion: { in: %w[active pending disabled] }

  scope :active, -> { where(status: "active") }
  scope :pending, -> { where(status: "pending") }
  scope :visible, -> { where(visible: true) }

  before_validation :set_defaults, on: :create

  def definition
    ModuleDefinition.find(module_key)
  end

  def active?
    status == "active"
  end

  def pending?
    status == "pending"
  end

  private

  def set_defaults
    self.enabled_at ||= Time.current
    self.status ||= "active"
  end
end
