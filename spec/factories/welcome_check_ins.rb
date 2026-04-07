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
FactoryBot.define do
  factory :welcome_check_in do
    user
    sent_at { Time.current }
  end
end
