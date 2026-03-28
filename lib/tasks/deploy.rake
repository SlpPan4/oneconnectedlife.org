desc "Deploy to production via Kamal (rebuilds Tailwind CSS first)"
task :deploy do
  require "dotenv"
  Dotenv.load

  unless ENV["KAMAL_REGISTRY_PASSWORD"]
    abort "Set KAMAL_REGISTRY_PASSWORD in .env or shell"
  end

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
