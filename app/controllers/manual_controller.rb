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
    @my_shares       = Current.user.missing_manual_shares_as_owner.includes(:recipient)
  end

  # GET /manual/answer (or /manual/answer/:question_id)
  def answer
    @profile = Current.user.missing_manual_profile!

    if params[:question_id].present?
      question = MissingManualQuestion.available_to(Current.user).find(params[:question_id])
      @questions = [question]
    else
      @questions = next_unanswered_batch(@profile.questions_per_page)
    end

    if @questions.empty?
      redirect_to manual_root_path, notice: "You've answered everything available right now. Lovely."
      return
    end

    @entries = @questions.map do |q|
      Current.user.missing_manual_entries.find_by(missing_manual_question_id: q.id) ||
        MissingManualEntry.new_for(user: Current.user, question: q)
    end
  end

  # POST /manual/answer
  def save_answer
    question = MissingManualQuestion.available_to(Current.user).find(params[:question_id])
    entry    = Current.user.missing_manual_entries.find_or_initialize_by(missing_manual_question: question)

    if params[:skip].present?
      redirect_to manual_answer_path and return
    end

    entry.assign_attributes(entry_params)
    entry.contexts = Array(params.dig(:missing_manual_entry, :contexts)).reject(&:blank?)

    if entry.answer.to_s.strip.blank?
      flash[:alert] = "Add an answer or hit Skip."
      redirect_to manual_answer_question_path(question_id: question.id) and return
    end

    entry.save!
    redirect_to manual_answer_path
  end

  # GET /manual/questions
  def questions
    @profile = Current.user.missing_manual_profile!
    @answered_ids = Current.user.missing_manual_entries.answered.pluck(:missing_manual_question_id).to_set
    @questions_by_category = MissingManualQuestion.available_to(Current.user)
                                                  .ordered
                                                  .group_by(&:category)
  end

  # GET /manual/from/:handle
  def from
    @owner = User.find_by!(handle: params[:handle])
    shares = MissingManualShare.for_owner_and_recipient(@owner, Current.user)
    if shares.empty?
      render plain: "No access to this manual.", status: :forbidden and return
    end

    contexts = shares.pluck(:context)
    @owner_profile = @owner.missing_manual_profile || @owner.build_missing_manual_profile

    @entries_by_category = @owner.missing_manual_entries
                                 .answered
                                 .where(privacy: [:shared, :public])
                                 .includes(:missing_manual_question)
                                 .select { |e| (e.contexts_array & contexts).any? }
                                 .sort_by { |e| [e.missing_manual_question.category, e.missing_manual_question.position] }
                                 .group_by { |e| e.missing_manual_question.category }
    @contexts = contexts
  end

  # PATCH /manual/profile
  def update_profile
    profile = Current.user.missing_manual_profile!
    profile.update(profile_params)
    redirect_back fallback_location: manual_root_path, notice: "Saved."
  end

  private

  def ensure_module_enabled
    Current.user&.enable_module!(:missing_manual)
  end

  def entry_params
    params.require(:missing_manual_entry).permit(:answer, :importance, :privacy)
  end

  def profile_params
    params.require(:missing_manual_profile).permit(:questions_per_page, :manual_title_style)
  end

  def next_unanswered_batch(n)
    answered_ids = Current.user.missing_manual_entries.answered.pluck(:missing_manual_question_id)
    MissingManualQuestion.available_to(Current.user)
                         .where.not(id: answered_ids)
                         .ordered
                         .limit(n)
                         .to_a
  end
end
