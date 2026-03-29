module Admin
  class ParticipantsController < BaseController
    def index
      @participants = Participant.left_joins(:video_participants)
        .select("participants.*, COUNT(video_participants.id) AS video_count")
        .group("participants.id")
        .order(:name)
    end

    def show
      @participant = Participant.find(params[:id])
      @videos = @participant.videos.includes(:video_modules).ordered
    end

    def new
      @participant = Participant.new
    end

    def create
      @participant = Participant.new(participant_params)
      if @participant.save
        redirect_to admin_participant_path(@participant), notice: "Participant created."
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
      @participant = Participant.find(params[:id])
    end

    def update
      @participant = Participant.find(params[:id])
      if @participant.update(participant_params)
        redirect_to admin_participant_path(@participant), notice: "Participant updated."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @participant = Participant.find(params[:id])
      @participant.destroy
      redirect_to admin_participants_path, notice: "Participant deleted."
    end

    private

    def participant_params
      params.require(:participant).permit(:name, :user_id)
    end
  end
end
