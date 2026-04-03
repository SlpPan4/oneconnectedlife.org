require "webmock/rspec"

# Allow localhost connections for Capybara browser tests
WebMock.disable_net_connect!(allow_localhost: true)
