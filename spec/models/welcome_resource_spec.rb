# == Schema Information
#
# Table name: welcome_resources
#
#  id         :integer          not null, primary key
#  body       :text
#  kind       :string           not null
#  position   :integer
#  title      :string           not null
#  url        :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_welcome_resources_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
require "rails_helper"

RSpec.describe WelcomeResource, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_inclusion_of(:kind).in_array(WelcomeResource::KINDS) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:user) }
  end

  describe ".ordered" do
    it "orders by position then id" do
      user = create(:user)
      a = create(:welcome_resource, user: user, title: "A")
      b = create(:welcome_resource, user: user, title: "B")
      c = create(:welcome_resource, user: user, title: "C")

      expect(user.welcome_resources.ordered.map(&:title)).to eq(%w[A B C])
    end
  end

  describe "auto position on create" do
    it "assigns the next position per user" do
      user = create(:user)
      r1 = create(:welcome_resource, user: user)
      r2 = create(:welcome_resource, user: user)
      r3 = create(:welcome_resource, user: user)

      expect([r1.position, r2.position, r3.position]).to eq([1, 2, 3])
    end
  end
end
