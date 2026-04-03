# == Schema Information
#
# Table name: friendships
#
#  id               :integer          not null, primary key
#  friend_name      :string           not null
#  friend_phone     :string           not null
#  last_check_in_at :datetime
#  status           :string           default("pending"), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  user_id          :integer          not null
#
# Indexes
#
#  index_friendships_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
FactoryBot.define do
  factory :friendship do
    user
    friend_name { "Jane Doe" }
    friend_phone { "+31612345678" }
    status { "pending" }
  end
end
