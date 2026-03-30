# == Schema Information
#
# Table name: module_settings
#
#  id          :integer          not null, primary key
#  access_type :string
#  color       :string
#  description :string
#  module_key  :string
#  name        :string
#  visibility  :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
# Indexes
#
#  index_module_settings_on_module_key  (module_key) UNIQUE
#
class ModuleSetting < ApplicationRecord
  VISIBILITIES = %w[public hidden].freeze
  ACCESS_TYPES = %w[join apply accept unlock].freeze
  COLORS = %w[
    blue-500 green-500 orange-500 pink-500 amber-500 rose-500 teal-500
    violet-500 lime-500 fuchsia-500 cyan-500 indigo-500 emerald-500
    slate-500 yellow-500 purple-600 sky-500 red-500
  ].freeze

  validates :module_key, presence: true, uniqueness: true,
    inclusion: { in: -> { ModuleDefinition.keys.map(&:to_s) } }
  validates :visibility, inclusion: { in: VISIBILITIES }, allow_nil: true
  validates :access_type, inclusion: { in: ACCESS_TYPES }, allow_nil: true
end
