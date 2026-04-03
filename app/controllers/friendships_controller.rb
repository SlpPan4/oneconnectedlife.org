class FriendshipsController < ApplicationController
  include RequireModule
  requires_module :friends_on_call

  def create
    @friendship = Current.user.friendships.build(friendship_params)

    respond_to do |format|
      if @friendship.save
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.append("friendships-list", partial: "friendships/friendship", locals: { friendship: @friendship }),
            turbo_stream.replace("friendship-form", partial: "friendships/form", locals: { friendship: Friendship.new }),
            turbo_stream.replace("circle-count", partial: "friends_dashboard/circle_count", locals: { count: Current.user.friendships.count })
          ]
        end
        format.html { redirect_to friends_root_path, notice: "#{@friendship.friend_name} has been added to your circle." }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("friendship-form", partial: "friendships/form", locals: { friendship: @friendship })
        end
        format.html { redirect_to friends_root_path, alert: @friendship.errors.full_messages.join(", ") }
      end
    end
  end

  def destroy
    @friendship = Current.user.friendships.find(params[:id])
    @friendship.destroy

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.remove(@friendship),
          turbo_stream.replace("circle-count", partial: "friends_dashboard/circle_count", locals: { count: Current.user.friendships.count })
        ]
      end
      format.html { redirect_to friends_root_path, notice: "#{@friendship.friend_name} has been removed from your circle." }
    end
  end

  private

  def friendship_params
    params.require(:friendship).permit(:friend_name, :friend_phone)
  end
end
