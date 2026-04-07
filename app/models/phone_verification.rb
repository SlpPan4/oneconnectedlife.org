# == Schema Information
#
# Table name: phone_verifications
#
#  id           :integer          not null, primary key
#  code         :string           not null
#  expires_at   :datetime         not null
#  phone_number :string           not null
#  sent_at      :datetime         not null
#  verified_at  :datetime
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :integer          not null
#
# Indexes
#
#  index_phone_verifications_on_user_id                   (user_id)
#  index_phone_verifications_on_user_id_and_phone_number  (user_id,phone_number)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class PhoneVerification < ApplicationRecord
  belongs_to :user

  validates :phone_number, presence: true,
    format: { with: /\A\+\d{10,15}\z/, message: "must be in international format (e.g., +31612345678)" }
  validates :code, presence: true
  validates :sent_at, presence: true
  validates :expires_at, presence: true

  scope :verified, -> { where.not(verified_at: nil) }
  scope :pending, -> { where(verified_at: nil).where("expires_at > ?", Time.current) }

  def verified?
    verified_at.present?
  end

  def expired?
    expires_at < Time.current
  end

  def verify!(entered_code)
    return false if verified? || expired?
    return false unless code == entered_code

    update!(verified_at: Time.current)
    user.update!(phone_number: phone_number) unless user.phone_number == phone_number
    true
  end
end
