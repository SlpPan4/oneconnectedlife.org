class FriendsDashboardController < ApplicationController
  include RequireModule
  requires_module :friends_on_call

  def show
    @friendships = Current.user.friendships.order(created_at: :desc)
    @friendship = Friendship.new
    @reflections = Current.user.friends_reflections.order(created_at: :desc).limit(5)
  end
end
