module Admin
  class PromisesController < BaseController
    def index
      @promises = Promise.includes(:performer, :customer)
      @promises = @promises.where(status: params[:status]) if params[:status].present?

      @sort_column = %w[title status deadline created_at performer customer promise_type].include?(params[:sort]) ? params[:sort] : "created_at"
      @sort_direction = params[:direction] == "asc" ? "asc" : "desc"

      @promises = case @sort_column
      when "performer"
        @promises.joins(:performer).order("users.name #{@sort_direction}")
      when "customer"
        @promises.joins(:customer).order("users.name #{@sort_direction}")
      else
        @promises.order("promises.#{@sort_column} #{@sort_direction}")
      end
    end

    def show
      @promise = Promise.find(params[:id])
      @versions = @promise.versions.includes(:actor).order(:version_number)
    end

    def edit
      @promise = Promise.find(params[:id])
    end

    def update
      @promise = Promise.find(params[:id])
      if @promise.update(promise_params)
        redirect_to admin_promise_path(@promise), notice: "Promise updated."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @promise = Promise.find(params[:id])
      @promise.destroy
      redirect_to admin_promises_path, notice: "Promise deleted."
    end

    private

    def promise_params
      params.require(:promise).permit(:title, :conditions_of_satisfaction, :so_that, :deadline, :status)
    end
  end
end
