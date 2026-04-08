# == Schema Information
#
# Table name: missing_manual_shares
#
#  id           :integer          not null, primary key
#  context      :string           not null
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  owner_id     :integer          not null
#  recipient_id :integer          not null
#
# Indexes
#
#  index_missing_manual_shares_on_owner_id      (owner_id)
#  index_missing_manual_shares_on_recipient_id  (recipient_id)
#  index_mm_shares_on_owner_recipient_context   (owner_id,recipient_id,context) UNIQUE
#
# Foreign Keys
#
#  owner_id      (owner_id => users.id)
#  recipient_id  (recipient_id => users.id)
#
FactoryBot.define do
  factory :missing_manual_share do
    owner factory: :user
    recipient factory: :user
    context { "dating" }
  end
end
