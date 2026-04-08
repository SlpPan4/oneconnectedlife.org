class MissingManualQuestionsController < ApplicationController
  include RequireModule
  before_action :ensure_module_enabled
  requires_module :missing_manual

  def new
    @question = MissingManualQuestion.new
    @categories = MissingManualQuestion.distinct.pluck(:category).sort
    @contexts = MissingManualEntry::CONTEXT_KEYS
  end

  def create
    @question = MissingManualQuestion.new(question_params.merge(creator: Current.user))
    @question.visibility = params[:share_with_community].present? ? :pending : :private

    if @question.save
      redirect_to manual_answer_question_path(question_id: @question.id),
                  notice: @question.visibility_pending? ? "Submitted for community review. You can already use it." : "Saved. It's yours to answer."
    else
      @categories = MissingManualQuestion.distinct.pluck(:category).sort
      @contexts = MissingManualEntry::CONTEXT_KEYS
      render :new, status: :unprocessable_entity
    end
  end

  private

  def ensure_module_enabled
    Current.user&.enable_module!(:missing_manual)
  end

  def question_params
    permitted = params.require(:missing_manual_question).permit(:text, :category, :default_importance)
    contexts = Array(params.dig(:missing_manual_question, :default_contexts)).reject(&:blank?)
    permitted.merge(default_contexts: contexts)
  end
end
