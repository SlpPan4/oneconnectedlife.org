class GamePlay < ApplicationRecord
  belongs_to :participant
  belongs_to :connection_game
  belongs_to :event_session, optional: true
end
