require "capybara/rspec"
require "capybara-playwright-driver"

Capybara.register_driver :playwright do |app|
  Capybara::Playwright::Driver.new(app,
    browser_type: :chromium,
    headless: ENV.fetch("HEADLESS", "true") != "false",
    slowMo: ENV["SLOWMO"]&.to_f,
    viewport: { width: 1280, height: 720 },
    playwright_cli_executable_path: "npx playwright@1.58.1"
  )
end

Capybara.default_driver = :rack_test
Capybara.javascript_driver = :playwright
Capybara.default_max_wait_time = 20
Capybara.server = :puma, { Silent: true }

module SystemTestHelpers
  def sign_in(user)
    visit new_session_path
    fill_in "Email", with: user.email_address
    click_button "Continue"
    fill_in "Password", with: "password123"
    click_button "Sign in"
    # Wait for the post-sign-in navigation to complete before the next visit,
    # otherwise the session cookie may not be set in time.
    expect(page).to have_no_field("Password", wait: 5)
  end
end

RSpec.configure do |config|
  config.include SystemTestHelpers, type: :system

  config.include SystemTestHelpers, type: :feature

  config.before(:each, type: :feature) do
    Capybara.current_driver = :playwright
    # Jobs need to actually run (e.g., Fernando's delayed acceptance)
    ActiveJob::Base.queue_adapter = :async
  end

  config.after(:each, type: :feature) do
    ActiveJob::Base.queue_adapter = :test
    Capybara.use_default_driver
  end
end
