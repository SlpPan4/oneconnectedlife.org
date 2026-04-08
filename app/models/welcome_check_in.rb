# == Schema Information
#
# Table name: welcome_check_ins
#
#  id             :integer          not null, primary key
#  description    :text
#  responded_at   :datetime
#  score          :integer
#  sent_at        :datetime         not null
#  strategy_shown :string
#  token          :string           not null
#  welcomed       :boolean          default(FALSE), not null
#  welcomed_at    :datetime
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  user_id        :integer          not null
#
# Indexes
#
#  index_welcome_check_ins_on_token                (token) UNIQUE
#  index_welcome_check_ins_on_user_id              (user_id)
#  index_welcome_check_ins_on_user_id_and_sent_at  (user_id,sent_at)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class WelcomeCheckIn < ApplicationRecord
  belongs_to :user
  has_many :reflections, as: :reflectable, dependent: :destroy

  validates :token, presence: true, uniqueness: true
  validates :score, inclusion: { in: -10..10 }, allow_nil: true

  before_validation :generate_token, on: :create

  scope :recent, -> { where("sent_at > ?", 7.days.ago).order(sent_at: :desc) }
  scope :responded, -> { where.not(responded_at: nil) }
  scope :today, -> { where("sent_at > ?", Time.current.beginning_of_day) }

  def responded?
    responded_at.present?
  end

  def welcomed?
    welcomed
  end

  private

  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(16)
  end
end
