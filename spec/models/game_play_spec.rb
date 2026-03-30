require "rails_helper"

RSpec.describe GamePlay, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:participant) }
    it { is_expected.to belong_to(:connection_game) }
    it { is_expected.to belong_to(:event_session).optional }
  end
end
