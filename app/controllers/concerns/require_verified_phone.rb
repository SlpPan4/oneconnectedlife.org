module RequireVerifiedPhone
  extend ActiveSupport::Concern

  class_methods do
    def requires_verified_phone
      before_action :ensure_phone_verified
    end
  end

  private

  def ensure_phone_verified
    return if Current.user.phone_verified?

    redirect_to new_phone_verification_path(return_to: request.path)
  end
end
