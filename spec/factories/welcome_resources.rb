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
FactoryBot.define do
  factory :welcome_resource do
    user
    title { "This too shall pass" }
    kind { "quote" }
    body { "Whatever you're feeling, it has passed before and will again." }
  end
end
