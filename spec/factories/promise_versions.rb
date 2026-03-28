# == Schema Information
#
# Table name: promise_versions
#
#  id                         :integer          not null, primary key
#  action                     :string           not null
#  conditions_of_satisfaction :text
#  deadline                   :datetime
#  note                       :text
#  so_that                    :text
#  title                      :string
#  version_number             :integer          not null
#  created_at                 :datetime         not null
#  actor_id                   :integer          not null
#  promise_id                 :integer          not null
#
# Indexes
#
#  index_promise_versions_on_actor_id                       (actor_id)
#  index_promise_versions_on_promise_id                     (promise_id)
#  index_promise_versions_on_promise_id_and_version_number  (promise_id,version_number) UNIQUE
#
# Foreign Keys
#
#  actor_id    (actor_id => users.id)
#  promise_id  (promise_id => promises.id)
#
FactoryBot.define do
  factory :promise_version do
    association :promise
    association :actor, factory: :user
    version_number { 1 }
    action { "offered" }
    conditions_of_satisfaction { "Run 3 miles" }
    so_that { "Build exercise habit" }
    deadline { 1.day.from_now }
  end
end
