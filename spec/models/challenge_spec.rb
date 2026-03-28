# == Schema Information
#
# Table name: challenges
#
#  id                :integer          not null, primary key
#  available         :boolean          default(TRUE), not null
#  description       :text
#  duration_days     :integer          not null
#  name              :string           not null
#  recurring         :boolean          default(FALSE), not null
#  reward_text       :text
#  success_threshold :integer
#  target_count      :integer          not null
#  verification_key  :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#
# Indexes
#
#  index_challenges_on_verification_key  (verification_key) UNIQUE
#
require 'rails_helper'

RSpec.describe Challenge, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
