module Admin
  class AktionsController < BaseController
    def index
      @aktions = Aktion.includes(:user, :verb)

      # User filter
      if params[:user_id].present?
        @aktions = @aktions.where(user_id: params[:user_id])
      end

      # Date filter
      if params[:date].present?
        date = Date.parse(params[:date])
        @aktions = @aktions.for_date(date)
      end

      # Verb filter
      if params[:verb].present?
        @aktions = @aktions.joins(:verb).where(verbs: { name: params[:verb] })
      end

      # Status filter
      case params[:status]
      when "completed" then @aktions = @aktions.where(completed: true)
      when "stopped"   then @aktions = @aktions.where(completed: false)
      end

      # Sorting
      @sort_column = %w[timeslot focus verb flow_score value_score completed user].include?(params[:sort]) ? params[:sort] : "timeslot"
      @sort_direction = params[:direction] == "asc" ? "asc" : "desc"

      @aktions = case @sort_column
      when "verb"
        @aktions.left_joins(:verb).order("verbs.name #{@sort_direction}")
      when "user"
        @aktions.joins(:user).order("users.name #{@sort_direction}")
      else
        @aktions.order("aktions.#{@sort_column} #{@sort_direction}")
      end

      # Users for filter dropdown (only those with aktions)
      @users = User.where(id: Aktion.select(:user_id).distinct).order(:name)
      # Verbs for filter dropdown
      @verbs = Verb.where(id: Aktion.select(:verb_id).distinct).order(:name)
    end

    def show
      @aktion = Aktion.find(params[:id])
    end
  end
end
