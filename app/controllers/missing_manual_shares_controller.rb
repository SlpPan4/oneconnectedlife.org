class MissingManualSharesController < ApplicationController
  include RequireModule
  before_action :ensure_module_enabled
  requires_module :missing_manual

  def new
    @share = MissingManualShare.new
    @contexts = MissingManualEntry::CONTEXT_KEYS
  end

  def create
    handle = params.dig(:missing_manual_share, :recipient_handle).to_s.strip.delete_prefix("@")
    recipient = User.find_by("LOWER(handle) = ?", handle.downcase)

    unless recipient
      redirect_to new_missing_manual_share_path, alert: "Couldn't find a user with handle @#{handle}." and return
    end

    @share = MissingManualShare.new(
      owner: Current.user,
      recipient: recipient,
      context: params.dig(:missing_manual_share, :context)
    )

    if @share.save
      Notification.create!(
        user: recipient,
        notification_type: "missing_manual_share",
        title: "#{Current.user.display_name} shared their Missing Manual",
        body: "#{Current.user.display_name} just handed you their Missing Manual (for #{@share.context.tr("_", " ")}). Treat it gently."
      )
      redirect_to manual_root_path, notice: "Shared with @#{recipient.handle}."
    elsif @share.errors[:owner_id].any?
      redirect_to manual_root_path, notice: "Already shared with @#{recipient.handle} for #{@share.context}."
    else
      @contexts = MissingManualEntry::CONTEXT_KEYS
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    share = Current.user.missing_manual_shares_as_owner.find(params[:id])
    share.destroy
    redirect_to manual_root_path, notice: "Revoked."
  end

  private

  def ensure_module_enabled
    Current.user&.enable_module!(:missing_manual)
  end
end
