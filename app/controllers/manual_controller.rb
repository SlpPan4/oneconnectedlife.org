class ManualController < ApplicationController
  include RequireModule
  before_action :ensure_module_enabled
  requires_module :missing_manual

  def index
    @profile = Current.user.missing_manual_profile!
    @entries_by_category = Current.user.missing_manual_entries
                                  .answered
                                  .includes(:missing_manual_question)
                                  .sort_by { |e| [e.missing_manual_question.category, e.missing_manual_question.position] }
                                  .group_by { |e| e.missing_manual_question.category }
    @total_questions = MissingManualQuestion.available_to(Current.user).count
    @answered_count  = Current.user.missing_manual_entries.answered.count
  end

  private

  def ensure_module_enabled
    Current.user&.enable_module!(:missing_manual)
  end
end
