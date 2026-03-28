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
class PromiseVersion < ApplicationRecord
  belongs_to :promise
  belongs_to :actor, class_name: "User"

  validates :version_number, presence: true
  validates :action, presence: true
end
