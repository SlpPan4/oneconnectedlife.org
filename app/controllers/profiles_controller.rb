class ProfilesController < ApplicationController
  allow_unauthenticated_access only: :show

  def show
    @user = User.find_by!(handle: params[:handle])
    @widgets = @user.enabled_widgets
    @is_owner = authenticated? && Current.user == @user

    @public_manual_entries_by_category = @user.missing_manual_entries
                                              .answered
                                              .where(privacy: :public)
                                              .includes(:missing_manual_question)
                                              .sort_by { |e| [e.missing_manual_question.category, e.missing_manual_question.position] }
                                              .group_by { |e| e.missing_manual_question.category }
    @manual_profile = @user.missing_manual_profile
  end

  def edit
    @user = Current.user
    @available_widgets = ProfileWidget::AVAILABLE_WIDGETS
    @widgets = @user.profile_widgets.index_by(&:widget_key)
  end

  def update
    @user = Current.user

    widget_params = params.permit(widgets: {})
    ProfileWidget::AVAILABLE_WIDGETS.each_key do |key|
      key_s = key.to_s
      widget = @user.profile_widgets.find_or_initialize_by(widget_key: key_s)
      widget.enabled = widget_params.dig(:widgets, key_s) == "1"
      widget.position ||= ProfileWidget::AVAILABLE_WIDGETS.keys.index(key)
      widget.save!
    end

    redirect_to whois_path(handle: @user.handle), notice: "Profile updated."
  end
end
