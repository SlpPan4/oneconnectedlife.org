# == Schema Information
#
# Table name: connection_games
#
#  id               :integer          not null, primary key
#  active           :boolean          default(TRUE), not null
#  aliases          :text
#  complexity       :string
#  connection_level :string
#  description      :text
#  domain           :string
#  group_size_max   :integer
#  group_size_min   :integer
#  haiku            :text
#  importance       :string
#  intensity        :string
#  name             :string           not null
#  online           :boolean          default(FALSE), not null
#  position         :integer
#  rules            :text
#  stewards         :string
#  why_we_play      :text
#  wild_card        :boolean          default(FALSE), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  coda_row_id      :string
#
# Indexes
#
#  index_connection_games_on_name  (name) UNIQUE
#
require "rails_helper"

RSpec.describe ConnectionGame do
  describe "validations" do
    subject { build(:connection_game) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }

    it {
      expect(subject).to validate_inclusion_of(:connection_level)
        .in_array(ConnectionGame::CONNECTION_LEVELS)
        .allow_nil
    }

    it {
      expect(subject).to validate_inclusion_of(:intensity)
        .in_array(ConnectionGame::INTENSITIES)
        .allow_nil
    }

    it {
      expect(subject).to validate_inclusion_of(:domain)
        .in_array(ConnectionGame::DOMAINS)
        .allow_nil
    }

    it {
      expect(subject).to validate_inclusion_of(:complexity)
        .in_array(ConnectionGame::COMPLEXITIES)
        .allow_nil
    }

    it {
      expect(subject).to validate_inclusion_of(:importance)
        .in_array(ConnectionGame::IMPORTANCES)
        .allow_nil
    }
  end

  describe "scopes" do
    let!(:active_game) { create(:connection_game, name: "Council", active: true) }
    let!(:inactive_game) { create(:connection_game, name: "Retired Game", active: false) }
    let!(:mild_game) { create(:connection_game, name: "Poof", intensity: "mild", connection_level: "group") }
    let!(:hot_game) { create(:connection_game, name: "Wild Card", intensity: "hot", connection_level: "group") }

    it ".active returns only active games" do
      expect(ConnectionGame.active).to include(active_game)
      expect(ConnectionGame.active).not_to include(inactive_game)
    end

    it ".by_intensity filters by intensity" do
      expect(ConnectionGame.by_intensity("mild")).to include(mild_game)
      expect(ConnectionGame.by_intensity("mild")).not_to include(hot_game)
    end

    it ".by_connection_level filters by connection level" do
      expect(ConnectionGame.by_connection_level("group")).to include(mild_game, hot_game)
    end
  end
end
