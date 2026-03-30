class HipsyService
  BASE_URL = "https://api.hipsy.nl/v1"

  def initialize(api_key: ENV["HIPSY_API_KEY"])
    @api_key = api_key
  end

  def list_events(organisation_slug)
    get("/organisation/#{organisation_slug}/events")
  end

  def list_orders(organisation_slug)
    get("/organisation/#{organisation_slug}/orders")
  end

  private

  def get(path)
    uri = URI("#{BASE_URL}#{path}")
    request = Net::HTTP::Get.new(uri)
    request["Accept"] = "application/json"
    request["Authorization"] = "Bearer #{@api_key}"

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    JSON.parse(response.body)
  end
end
