# == Schema Information
#
# Table name: training_lessons
#
#  id         :integer          not null, primary key
#  body       :text
#  free       :boolean          default(FALSE), not null
#  position   :integer          default(0), not null
#  published  :boolean          default(FALSE), not null
#  slug       :string
#  title      :string
#  video_url  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_training_lessons_on_slug  (slug) UNIQUE
#
require 'rails_helper'

RSpec.describe TrainingLesson, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
