# == Schema Information
#
# Table name: game_plays
#
#  id                 :integer          not null, primary key
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  connection_game_id :integer          not null
#  event_session_id   :integer
#  participant_id     :integer          not null
#
# Indexes
#
#  index_game_plays_on_connection_game_id  (connection_game_id)
#  index_game_plays_on_event_session_id    (event_session_id)
#  index_game_plays_on_participant_id      (participant_id)
#  index_game_plays_uniqueness             (participant_id,connection_game_id,event_session_id) UNIQUE
#
# Foreign Keys
#
#  connection_game_id  (connection_game_id => connection_games.id)
#  event_session_id    (event_session_id => event_sessions.id)
#  participant_id      (participant_id => participants.id)
#
class GamePlay < ApplicationRecord
  belongs_to :participant
  belongs_to :connection_game
  belongs_to :event_session, optional: true
  has_many :reflections, as: :reflectable, dependent: :destroy
end
