# == Schema Information
#
# Table name: missing_manual_entries
#
#  id                         :integer          not null, primary key
#  answer                     :text
#  contexts                   :json
#  importance                 :integer
#  privacy                    :integer          default("private"), not null
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  missing_manual_question_id :integer          not null
#  user_id                    :integer          not null
#
# Indexes
#
#  index_missing_manual_entries_on_missing_manual_question_id  (missing_manual_question_id)
#  index_missing_manual_entries_on_user_id                     (user_id)
#  index_mm_entries_on_user_and_question                       (user_id,missing_manual_question_id) UNIQUE
#
# Foreign Keys
#
#  missing_manual_question_id  (missing_manual_question_id => missing_manual_questions.id)
#  user_id                     (user_id => users.id)
#
FactoryBot.define do
  factory :missing_manual_entry do
    user
    missing_manual_question
    answer { "An honest answer." }
    importance { :clear_yes }
    contexts { [] }
    privacy { :private }
  end
end
