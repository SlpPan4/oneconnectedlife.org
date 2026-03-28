module Admin
  class UsersController < BaseController
    skip_before_action :require_admin, only: :stop_impersonating
    before_action :require_impersonating, only: :stop_impersonating
    def index
      @users = User.where(bot: false).order(created_at: :desc)
    end

    def show
      @user = User.find(params[:id])
      @promises = @user.promises_as_performer.includes(:customer).order(created_at: :desc)
    end

    def impersonate
      user = User.find(params[:id])
      if user.bot?
        redirect_to admin_users_path, alert: "Cannot impersonate a bot."
        return
      end

      session[:admin_user_id] = Current.user.id
      start_new_session_for(user)
      redirect_to root_path, notice: "Now impersonating #{user.display_name}."
    end

    def stop_impersonating
      admin = User.find(session[:admin_user_id])
      session.delete(:admin_user_id)
      start_new_session_for(admin)
      redirect_to admin_users_path, notice: "Stopped impersonating."
    end

    private

    def require_impersonating
      unless session[:admin_user_id].present?
        redirect_to root_path, alert: "Not impersonating anyone."
      end
    end
  end
end
