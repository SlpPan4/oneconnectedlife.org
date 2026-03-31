desc "Deploy to production via Kamal (rebuilds Tailwind CSS first)"
task :deploy do
  require "dotenv"
  require "open3"
  Dotenv.load

  unless ENV["KAMAL_REGISTRY_PASSWORD"]
    abort "Set KAMAL_REGISTRY_PASSWORD in .env or shell"
  end

  local_sha = `git rev-parse HEAD`.strip
  remote_version, _ = Open3.capture2("bin/kamal app version 2>/dev/null")
  remote_sha = remote_version.strip

  if remote_sha == local_sha
    puts "Already running #{local_sha[0..6]} — nothing to deploy."
    next
  end

  puts "Deploying #{local_sha[0..6]} (currently running #{remote_sha[0..6]})..."
  sh "bin/rails tailwindcss:build"
  sh "bin/kamal deploy"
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
