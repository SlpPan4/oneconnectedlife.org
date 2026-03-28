desc "Deploy to production via Kamal (rebuilds Tailwind CSS first)"
task :deploy do
  unless ENV["KAMAL_REGISTRY_PASSWORD"]
    abort "Set KAMAL_REGISTRY_PASSWORD first: export KAMAL_REGISTRY_PASSWORD=ghp_..."
  end

  sh "bin/rails tailwindcss:build"
  sh "bin/kamal deploy"
end
