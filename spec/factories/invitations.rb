# == Schema Information
#
# Table name: invitations
#
#  id         :integer          not null, primary key
#  email      :string           not null
#  expires_at :datetime         not null
#  name       :string           not null
#  status     :string           default("pending"), not null
#  token      :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  inviter_id :integer          not null
#
# Indexes
#
#  index_invitations_on_inviter_id            (inviter_id)
#  index_invitations_on_inviter_id_and_email  (inviter_id,email)
#  index_invitations_on_token                 (token) UNIQUE
#
# Foreign Keys
#
#  inviter_id  (inviter_id => users.id)
#
FactoryBot.define do
  factory :invitation do
    association :inviter, factory: :user
    sequence(:email) { |n| "friend#{n}@example.com" }
    name { "A Friend" }
    status { "pending" }
  end
end
