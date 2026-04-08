module Admin
  class MissingManualQuestionsController < BaseController
    def index
      @questions = MissingManualQuestion.where(visibility: :pending).includes(:creator).order(:created_at)
    end

    def update
      @question = MissingManualQuestion.find(params[:id])

      action = params[:decision]
      case action
      when "approve"
        @question.assign_attributes(question_params)
        @question.visibility = :public
        @question.save!
        notify(@question.creator, title: "Your Missing Manual question was approved",
               body: "Your question \"#{@question.text}\" is now in the shared catalog.")
        redirect_to admin_missing_manual_questions_path, notice: "Approved."
      when "reject"
        @question.update!(visibility: :private)
        notify(@question.creator, title: "Your Missing Manual question wasn't a fit for the shared catalog",
               body: params[:reason].presence || "It's still yours to use privately.")
        redirect_to admin_missing_manual_questions_path, notice: "Rejected (kept private for the user)."
      else
        redirect_to admin_missing_manual_questions_path, alert: "Unknown decision."
      end
    end

    private

    def question_params
      params.require(:missing_manual_question).permit(:text, :category, :default_importance)
    end

    def notify(user, title:, body:)
      return unless user
      Notification.create!(
        user: user,
        notification_type: "missing_manual_moderation",
        title: title,
        body: body
      )
    end
  end
end
