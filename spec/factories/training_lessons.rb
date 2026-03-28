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
FactoryBot.define do
  factory :training_lesson do
    title { "MyString" }
    slug { "MyString" }
    body { "MyText" }
    video_url { "MyString" }
    position { 1 }
    published { false }
    free { false }
  end
end
