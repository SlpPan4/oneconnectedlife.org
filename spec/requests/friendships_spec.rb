require "rails_helper"

RSpec.describe "Friendships", type: :request do
  let(:user) { create(:user) }

  before do
    sign_in_as(user)
    enable_module_for(user, :friends_on_call)
  end

  describe "POST /friendships" do
    it "creates a friendship" do
      expect {
        post friendships_path, params: { friendship: { friend_name: "Bob", friend_phone: "+31612345678" } }
      }.to change(Friendship, :count).by(1)

      expect(response).to redirect_to(friends_root_path)
      follow_redirect!
      expect(response.body).to include("Bob")
    end

    it "rejects invalid phone numbers" do
      expect {
        post friendships_path, params: { friendship: { friend_name: "Bob", friend_phone: "invalid" } }
      }.not_to change(Friendship, :count)
    end
  end

  describe "DELETE /friendships/:id" do
    it "removes a friendship" do
      friendship = create(:friendship, user: user, friend_name: "Alice")

      expect {
        delete friendship_path(friendship)
      }.to change(Friendship, :count).by(-1)

      expect(response).to redirect_to(friends_root_path)
    end
  end
end
