module Training
  class LessonsController < ApplicationController
      include RequireModule
      requires_module :promise_tracker
    def index
      @lessons = TrainingLesson.published.ordered
    end

    def show
      @lesson = TrainingLesson.published.find_by!(slug: params[:id])

      if @lesson.locked_for?(Current.user)
        redirect_to training_lessons_path, alert: "This lesson requires a training subscription."
      end
    end
  end
end
