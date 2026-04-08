class ReflectionsController < ApplicationController
  REFLECTABLE_MODELS = {
    "EventSession"   => EventSession,
    "GamePlay"       => GamePlay,
    "Video"          => Video,
    "WelcomeCheckIn" => WelcomeCheckIn
  }.freeze

  def new
    @reflectable = find_reflectable
    @reflection = Current.user.reflections.new(reflectable: @reflectable)
    # Legacy var for the existing view
    @event_session = @reflectable if @reflectable.is_a?(EventSession)
  end

  def create
    @reflectable = find_reflectable(reflection_params[:reflectable_type], reflection_params[:reflectable_id]) ||
                   find_reflectable_from_legacy

    @reflection = Current.user.reflections.new(
      content:     reflection_params[:content],
      reflectable: @reflectable,
      author_type: "participant"
    )

    if @reflection.save
      respond_to do |format|
        format.html { redirect_to redirect_target_for(@reflectable), notice: "Reflection saved." }
        format.turbo_stream
      end
    else
      @event_session = @reflectable if @reflectable.is_a?(EventSession)
      render :new, status: :unprocessable_content
    end
  end

  private

  def reflection_params
    params.require(:reflection).permit(:content, :reflectable_type, :reflectable_id, :event_session_id)
  end

  def find_reflectable(type = params[:reflectable_type], id = params[:reflectable_id])
    type = type.to_s
    return nil if type.blank?
    klass = REFLECTABLE_MODELS[type] or raise ActiveRecord::RecordNotFound
    record = klass.find(id)
    authorize_reflectable!(record)
    record
  end

  def find_reflectable_from_legacy
    legacy_id = reflection_params[:event_session_id].presence || params[:event_session_id]
    return nil unless legacy_id.present?
    record = EventSession.find(legacy_id)
    authorize_reflectable!(record)
    record
  end

  def authorize_reflectable!(record)
    case record
    when GamePlay
      raise ActiveRecord::RecordNotFound unless record.participant_id == Current.user.participant&.id
    when WelcomeCheckIn
      raise ActiveRecord::RecordNotFound unless record.user_id == Current.user.id
    when Video
      # Anyone signed in who can view the video can reflect.
      # The Video index/show controller already handles visibility for show.
      true
    when EventSession
      true
    end
  end

  def redirect_target_for(reflectable)
    case reflectable
    when Video           then video_path(reflectable)
    when WelcomeCheckIn  then welcome_check_in_path(token: reflectable.token)
    else                      cg_dashboard_path
    end
  end
end
