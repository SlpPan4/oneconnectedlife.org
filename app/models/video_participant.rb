# == Schema Information
#
# Table name: video_participants
#
#  id             :integer          not null, primary key
#  role           :string           default("participant"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  participant_id :integer          not null
#  video_id       :integer          not null
#
# Indexes
#
#  index_video_participants_on_participant_id               (participant_id)
#  index_video_participants_on_video_id                     (video_id)
#  index_video_participants_on_video_id_and_participant_id  (video_id,participant_id) UNIQUE
#
# Foreign Keys
#
#  participant_id  (participant_id => participants.id)
#  video_id        (video_id => videos.id)
#
class VideoParticipant < ApplicationRecord
  belongs_to :video
  belongs_to :participant

  ROLES = %w[host guest participant].freeze

  validates :role, presence: true, inclusion: { in: ROLES }
  validates :video_id, uniqueness: { scope: :participant_id }
end
