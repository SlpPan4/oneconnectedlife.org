require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Staging mirrors production but with more verbose logging and no forced SSL
  # (Kamal's proxy handles SSL termination).

  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  config.active_storage.service = :local

  # No forced SSL — staging runs behind a proxy that terminates SSL.
  config.assume_ssl = false
  config.force_ssl = false

  # More verbose logging than production to help catch issues.
  config.log_tags = [ :request_id ]
  config.logger   = ActiveSupport::TaggedLogging.logger(STDOUT)
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "debug")

  config.silence_healthcheck_path = "/up"

  config.active_support.report_deprecations = true

  config.cache_store = :solid_cache_store

  config.active_job.queue_adapter = :solid_queue
  config.solid_queue.connects_to = { database: { writing: :queue } }

  # Log emails instead of sending them by default.
  config.action_mailer.delivery_method = :logger
  config.action_mailer.default_url_options = { host: "staging.oneconnectedlife.org" }

  config.i18n.fallbacks = true
  config.active_record.dump_schema_after_migration = false
  config.active_record.attributes_for_inspect = [ :id ]

  config.hosts = [
    "staging.oneconnectedlife.org",
    IPAddr.new("0.0.0.0/0"),       # allow any IP during early staging
  ]

  config.host_authorization = { exclude: ->(request) { request.path == "/up" } }
end
