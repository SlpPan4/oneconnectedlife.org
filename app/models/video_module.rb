# == Schema Information
#
# Table name: video_modules
#
#  id         :integer          not null, primary key
#  module_key :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  video_id   :integer          not null
#
# Indexes
#
#  index_video_modules_on_video_id                 (video_id)
#  index_video_modules_on_video_id_and_module_key  (video_id,module_key) UNIQUE
#
# Foreign Keys
#
#  video_id  (video_id => videos.id)
#
class VideoModule < ApplicationRecord
  belongs_to :video

  validates :module_key, presence: true,
    inclusion: { in: ->(_) { ModuleDefinition.keys.map(&:to_s) } },
    uniqueness: { scope: :video_id }
end
