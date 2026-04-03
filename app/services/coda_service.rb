class CodaService
  BASE_URL = "https://coda.io/apis/v1"

  def initialize(api_token: ENV["CODA_API_TOKEN"])
    @api_token = api_token
  end

  def list_docs
    get("/docs")["items"] || []
  end

  def get_doc(doc_id:)
    get("/docs/#{doc_id}")
  end

  def list_tables(doc_id:)
    get("/docs/#{doc_id}/tables")["items"] || []
  end

  def list_columns(doc_id:, table_id:)
    get("/docs/#{doc_id}/tables/#{table_id}/columns")["items"] || []
  end

  def list_rows(doc_id:, table_id:, limit: 500)
    rows = []
    page_token = nil

    loop do
      params = { limit: [ limit - rows.size, 500 ].min, valueFormat: "simple" }
      params[:pageToken] = page_token if page_token

      result = get("/docs/#{doc_id}/tables/#{table_id}/rows", params)
      rows.concat(result["items"] || [])

      page_token = result.dig("nextPageToken")
      break if page_token.nil? || rows.size >= limit
    end

    rows
  end

  private

  def get(path, params = {})
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params) if params.any?
    request = Net::HTTP::Get.new(uri)
    execute(uri, request)
  end

  def execute(uri, request)
    request["Authorization"] = "Bearer #{@api_token}"
    request["Accept"] = "application/json"

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    JSON.parse(response.body)
  end
end
