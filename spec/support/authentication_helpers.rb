module AuthenticationHelpers
  def sign_in_as(user)
    post session_path, params: { email_address: user.email_address, password: "password123" }
  end

  def enable_module_for(user, module_key)
    user.enable_module!(module_key)
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
