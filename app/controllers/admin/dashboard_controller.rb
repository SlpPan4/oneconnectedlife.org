module Admin
  class DashboardController < BaseController
    def show
      @user_count = User.where(bot: false).count
      @promise_count = Promise.count
      @active_promise_count = Promise.where(status: "in_progress").count
      @satisfied_count = Promise.where(status: "satisfied").count
      @lapsed_count = Promise.where(status: "lapsed").count
      @aktion_count = Aktion.count
      @recent_users = User.where(bot: false).order(created_at: :desc).limit(10)
    end
  end
end
