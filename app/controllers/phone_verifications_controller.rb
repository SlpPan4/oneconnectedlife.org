class PhoneVerificationsController < ApplicationController
  SANDBOX_NUMBER = "+14155238886"
  CODE_EXPIRY = 10.minutes

  def new
    @phone_number = Current.user.phone_number
    @sandbox = sandbox?
    @return_to = params[:return_to]
  end

  def create
    phone_number = params[:phone_number]&.gsub(/\s/, "")

    unless phone_number&.match?(/\A\+\d{10,15}\z/)
      redirect_to new_phone_verification_path(return_to: params[:return_to]),
        alert: "Please enter a valid phone number in international format (e.g., +31612345678)."
      return
    end

    Current.user.update!(phone_number: phone_number)

    code = rand(100_000..999_999).to_s
    verification = Current.user.phone_verifications.create!(
      phone_number: phone_number,
      code: code,
      sent_at: Time.current,
      expires_at: CODE_EXPIRY.from_now
    )

    SmsDeliveryService.new(
      to: phone_number,
      body: "Your One Connected Life verification code is: #{code}",
      channel: :whatsapp
    ).deliver

    redirect_to verify_phone_verification_path(verification, return_to: params[:return_to])
  rescue => e
    redirect_to new_phone_verification_path(return_to: params[:return_to]),
      alert: "Could not send verification code: #{e.message}"
  end

  def verify
    @verification = Current.user.phone_verifications.find(params[:id])
    @return_to = params[:return_to]
  end

  def confirm
    @verification = Current.user.phone_verifications.find(params[:id])
    @return_to = params[:return_to]

    if @verification.expired?
      redirect_to new_phone_verification_path(return_to: @return_to),
        alert: "Code expired. Please request a new one."
      return
    end

    if @verification.verify!(params[:code]&.strip)
      redirect_to(@return_to.presence || root_path, notice: "Phone number verified!")
    else
      flash.now[:alert] = "Invalid code. Please try again."
      render :verify, status: :unprocessable_entity
    end
  end

  private

  def sandbox?
    ENV.fetch("TWILIO_WHATSAPP_NUMBER", "") == SANDBOX_NUMBER
  end
end
