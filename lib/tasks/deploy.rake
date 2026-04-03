DEPLOY_LOCK = "/tmp/ocl_deploy.lock"
AUTODEPLOY_OFF = "/tmp/ocl_autodeploy_off"

def with_deploy_lock(destination = "production")
  if File.exist?(DEPLOY_LOCK)
    lock_info = File.read(DEPLOY_LOCK)
    abort "Deploy already in progress: #{lock_info}\nIf stale, run: rm #{DEPLOY_LOCK}"
  end

  File.write(DEPLOY_LOCK, "#{destination} deploy started at #{Time.now} by PID #{$$}")
  begin
    yield
  ensure
    File.delete(DEPLOY_LOCK) if File.exist?(DEPLOY_LOCK)
  end
end

def autodeploy_enabled?
  !File.exist?(AUTODEPLOY_OFF)
end

desc "Deploy to production via Kamal (rebuilds Tailwind CSS first)"
task :deploy do
  require "dotenv"
  require "open3"
  Dotenv.load

  unless ENV["KAMAL_REGISTRY_PASSWORD"]
    abort "Set KAMAL_REGISTRY_PASSWORD in .env or shell"
  end

  with_deploy_lock("production") do
    local_sha = `git rev-parse HEAD`.strip
    remote_version, _ = Open3.capture2("bin/kamal app version 2>/dev/null")
    remote_sha = remote_version[/[0-9a-f]{40}/] || remote_version.strip

    if remote_sha == local_sha
      puts "Already running #{local_sha[0..6]} — nothing to deploy."
      next
    end

    puts "Deploying #{local_sha[0..6]} (currently running #{remote_sha[0..6]})..."
    sh "bin/rails tailwindcss:build"
    sh "bin/kamal deploy"

    # Verify deploy succeeded
    new_version, _ = Open3.capture2("bin/kamal app version 2>/dev/null")
    deployed_sha = new_version[/[0-9a-f]{40}/] || new_version.strip
    if deployed_sha == local_sha
      puts "\nDeploy verified — production running #{local_sha[0..6]}"
      move_testing_locally_to_acceptance
    else
      puts "\nWARN: Deploy may have failed — expected #{local_sha[0..6]}, got #{deployed_sha[0..6]}"
    end
  end
end

namespace :deploy do
  desc "Deploy to staging via Kamal"
  task :staging do
    require "dotenv"
    Dotenv.load

    unless ENV["KAMAL_REGISTRY_PASSWORD"]
      abort "Set KAMAL_REGISTRY_PASSWORD in .env or shell"
    end

    unless ENV["STAGING_IP"].present?
      abort "Set STAGING_IP in .env"
    end

    with_deploy_lock("staging") do
      local_sha = `git rev-parse HEAD`.strip
      puts "Deploying #{local_sha[0..6]} to staging..."
      sh "bin/rails tailwindcss:build"
      sh "bin/kamal deploy -d staging"
      puts "\nStaging deploy complete — #{local_sha[0..6]}"
    end
  end
end

desc "First-time setup on production server"
task :setup do
  require "dotenv"
  Dotenv.load

  unless ENV["KAMAL_REGISTRY_PASSWORD"]
    abort "Set KAMAL_REGISTRY_PASSWORD in .env or shell"
  end

  sh "bin/rails tailwindcss:build"
  sh "bin/kamal setup"
end

namespace :setup do
  desc "First-time setup on staging server"
  task :staging do
    require "dotenv"
    Dotenv.load

    unless ENV["KAMAL_REGISTRY_PASSWORD"]
      abort "Set KAMAL_REGISTRY_PASSWORD in .env or shell"
    end

    unless ENV["STAGING_IP"].present?
      abort "Set STAGING_IP in .env"
    end

    sh "bin/rails tailwindcss:build"
    sh "bin/kamal setup -d staging"
  end
end

def move_testing_locally_to_acceptance
  require "open3"
  require "json"

  project_id = "PVT_kwHOACM8Js4BTM-H"
  field_id = "PVTSSF_lAHOACM8Js4BTM-HzhAgwuw"
  testing_locally_id = "5154a33c"
  acceptance_id = "c904355d"

  items_json, status = Open3.capture2("gh project item-list 1 --owner bluemihai --format json --limit 50")
  return unless status.success?

  items = JSON.parse(items_json)["items"]
  testing_items = items.select { |i| i["status"] == "Testing Locally" }

  if testing_items.empty?
    puts "No issues in 'Testing Locally' to promote."
    return
  end

  testing_items.each do |item|
    num = item.dig("content", "number")
    title = item.dig("content", "title")
    item_id = item["id"]

    _, status = Open3.capture2(
      "gh", "project", "item-edit",
      "--project-id", project_id,
      "--id", item_id,
      "--field-id", field_id,
      "--single-select-option-id", acceptance_id
    )

    if status.success?
      puts "  ##{num} → Acceptance Testing (#{title})"
    else
      puts "  WARN: Failed to move ##{num}"
    end
  end
end
