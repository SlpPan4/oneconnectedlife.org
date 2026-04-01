# == Schema Information
#
# Table name: profile_widgets
#
#  id         :integer          not null, primary key
#  enabled    :boolean          default(TRUE), not null
#  position   :integer
#  widget_key :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_profile_widgets_on_user_id                 (user_id)
#  index_profile_widgets_on_user_id_and_widget_key  (user_id,widget_key) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class ProfileWidget < ApplicationRecord
  AVAILABLE_WIDGETS = {
    life_updates: {
      name: "Life Updates",
      description: "Share video or text updates about your life.",
      icon: "video",
      partial: "profile_widgets/life_updates"
    }
  }.freeze

  belongs_to :user

  validates :widget_key, presence: true, inclusion: { in: AVAILABLE_WIDGETS.keys.map(&:to_s) }
  validates :widget_key, uniqueness: { scope: :user_id }

  scope :enabled, -> { where(enabled: true).order(:position) }

  def definition
    AVAILABLE_WIDGETS[widget_key.to_sym]
  end

  def name
    definition&.dig(:name)
  end
end
