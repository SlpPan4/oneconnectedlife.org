namespace :youtube do
  desc "Re-authorize Google OAuth with YouTube upload scope"
  task reauth: :environment do
    redirect_uri = "http://localhost:8089/callback"

    scopes = [
      "https://www.googleapis.com/auth/youtube.force-ssl",
      "https://www.googleapis.com/auth/youtube.upload",
      "https://www.googleapis.com/auth/calendar.readonly"
    ]

    auth_url = "https://accounts.google.com/o/oauth2/auth?" + URI.encode_www_form(
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      redirect_uri: redirect_uri,
      response_type: "code",
      scope: scopes.join(" "),
      access_type: "offline",
      prompt: "consent"
    )

    system("open", auth_url)

    puts
    puts "Browser opened. After you consent, copy the URL from the address bar."
    puts "(The page won't load — that's expected.)"
    puts
    print "Paste URL: "
    input = $stdin.gets.chomp

    code = if input.include?("code=")
      URI.decode_www_form_component(
        URI(input).query.split("&").find { |p| p.start_with?("code=") }.sub("code=", "")
      )
    else
      input
    end

    response = Net::HTTP.post_form(URI("https://oauth2.googleapis.com/token"), {
      code: code,
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      client_secret: ENV.fetch("GOOGLE_CLIENT_SECRET"),
      redirect_uri: redirect_uri,
      grant_type: "authorization_code"
    })

    data = JSON.parse(response.body)

    if data["error"]
      abort "Error: #{data['error']} — #{data['error_description']}"
    end

    puts
    puts "New refresh token:"
    puts data["refresh_token"]
    puts
    puts "Update GOOGLE_REFRESH_TOKEN in .env, then redeploy."
  end
end
