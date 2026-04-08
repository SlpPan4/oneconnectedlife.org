class CommentsController < ApplicationController
  COMMENTABLE_MODELS = { "Reflection" => Reflection }.freeze

  def create
    @commentable = find_commentable
    authorize_commentable!(@commentable)

    @comment = @commentable.comments.new(
      user: Current.user,
      content: comment_params[:content]
    )

    if @comment.save
      respond_to do |format|
        format.html { redirect_back fallback_location: cg_coaching_path, notice: "Comment posted." }
        format.turbo_stream
      end
    else
      respond_to do |format|
        format.html { redirect_back fallback_location: cg_coaching_path, alert: @comment.errors.full_messages.to_sentence }
      end
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:content, :commentable_type, :commentable_id)
  end

  def find_commentable
    type = comment_params[:commentable_type].to_s
    klass = COMMENTABLE_MODELS[type] or raise ActiveRecord::RecordNotFound
    klass.find(comment_params[:commentable_id])
  end

  def authorize_commentable!(commentable)
    case commentable
    when Reflection
      author = commentable.user
      allowed = (Current.user.id == author.id) || (author.coach_id.present? && author.coach_id == Current.user.id)
      raise ActiveRecord::RecordNotFound unless allowed
    else
      raise ActiveRecord::RecordNotFound
    end
  end
end
