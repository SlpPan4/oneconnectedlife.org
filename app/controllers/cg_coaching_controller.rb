class CgCoachingController < ApplicationController
  def show
    @coachees = Current.user.coachees.order(:name)
    @coachee_reflections = Reflection.where(user: @coachees)
                                     .includes(:user, comments: :user)
                                     .by_participant
                                     .recent

    @my_coach = Current.user.coach
    @my_thread = if @my_coach
      Reflection.where(user: Current.user)
                .includes(comments: :user)
                .by_participant
                .order(submitted_at: :asc)
    else
      Reflection.none
    end
  end
end
