# == Schema Information
#
# Table name: welcome_resources
#
#  id         :integer          not null, primary key
#  body       :text
#  kind       :string           not null
#  position   :integer
#  title      :string           not null
#  url        :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_welcome_resources_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class WelcomeResource < ApplicationRecord
  belongs_to :user

  KINDS = %w[quote link video note person].freeze

  validates :title, presence: true
  validates :kind, inclusion: { in: KINDS }

  scope :ordered, -> { order(:position, :id) }

  before_validation :assign_position, on: :create

  def has_url?
    url.present?
  end

  def has_body?
    body.present?
  end

  private

  def assign_position
    self.position ||= (user&.welcome_resources&.maximum(:position) || 0) + 1
  end
end
