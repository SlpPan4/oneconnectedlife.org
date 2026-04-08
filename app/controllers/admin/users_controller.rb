module Admin
  class UsersController < BaseController
    skip_before_action :require_admin, only: :stop_impersonating
    before_action :require_impersonating, only: :stop_impersonating
    SORTABLE_COLUMNS = %w[id name email_address created_at].freeze

    def index
      @sort = SORTABLE_COLUMNS.include?(params[:sort]) ? params[:sort] : "created_at"
      @dir  = params[:dir] == "asc" ? "asc" : "desc"
      @users = User.where(bot: false).order("#{@sort} #{@dir}")
    end

    def show
      @user = User.find(params[:id])
      @promises = @user.promises_as_performer.includes(:customer).order(created_at: :desc)
    end

    def update
      @user = User.find(params[:id])
      if @user.update(user_params)
        redirect_to admin_user_path(@user), notice: "#{@user.display_name} updated."
      else
        @promises = @user.promises_as_performer.includes(:customer).order(created_at: :desc)
        render :show, status: :unprocessable_content
      end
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

    def ban
      user = User.find(params[:id])
      if user.admin?
        redirect_to admin_user_path(user), alert: "Cannot ban an admin."
        return
      end
      user.ban!
      redirect_to admin_user_path(user), notice: "#{user.display_name} has been banned."
    end

    def unban
      user = User.find(params[:id])
      user.unban!
      redirect_to admin_user_path(user), notice: "#{user.display_name} has been unbanned."
    end

    def destroy
      user = User.find(params[:id])
      if user.admin?
        redirect_to admin_users_path, alert: "Cannot delete an admin."
        return
      end
      name = user.display_name
      user.destroy!
      redirect_to admin_users_path, notice: "#{name} has been deleted."
    end

    def stop_impersonating
      admin = User.find(session[:admin_user_id])
      session.delete(:admin_user_id)
      start_new_session_for(admin)
      redirect_to admin_users_path, notice: "Stopped impersonating."
    end

    private

    def user_params
      params.require(:user).permit(:coach_approved)
    end

    def require_impersonating
      unless session[:admin_user_id].present?
        redirect_to root_path, alert: "Not impersonating anyone."
      end
    end
  end
end
