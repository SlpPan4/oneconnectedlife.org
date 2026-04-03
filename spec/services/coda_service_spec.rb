require "rails_helper"

RSpec.describe CodaService do
  subject(:service) { described_class.new(api_token: "test-token") }

  describe "#initialize" do
    it "accepts an api_token" do
      expect(service).to be_a(CodaService)
    end

    it "defaults to ENV CODA_API_TOKEN" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("CODA_API_TOKEN").and_return("env-token")
      default_service = described_class.new
      expect(default_service).to be_a(CodaService)
    end
  end

  describe "#list_docs" do
    it "parses API response items" do
      response = { "items" => [ { "id" => "abc", "name" => "Test Doc" } ] }
      allow(service).to receive(:get).with("/docs").and_return(response)

      docs = service.list_docs
      expect(docs).to eq([ { "id" => "abc", "name" => "Test Doc" } ])
    end

    it "returns empty array when items is nil" do
      allow(service).to receive(:get).with("/docs").and_return({})
      expect(service.list_docs).to eq([])
    end
  end

  describe "#list_tables" do
    it "fetches tables for a doc" do
      response = { "items" => [ { "id" => "tbl1", "name" => "Games" } ] }
      allow(service).to receive(:get).with("/docs/abc/tables").and_return(response)

      tables = service.list_tables(doc_id: "abc")
      expect(tables.first["name"]).to eq("Games")
    end
  end

  describe "#list_rows" do
    it "fetches rows and handles pagination" do
      page1 = { "items" => [ { "id" => "r1", "name" => "Row 1", "values" => {} } ], "nextPageToken" => "tok2" }
      page2 = { "items" => [ { "id" => "r2", "name" => "Row 2", "values" => {} } ], "nextPageToken" => nil }

      call_count = 0
      allow(service).to receive(:get) do |_path, params|
        call_count += 1
        call_count == 1 ? page1 : page2
      end

      rows = service.list_rows(doc_id: "abc", table_id: "tbl1")
      expect(rows.size).to eq(2)
      expect(rows.map { |r| r["name"] }).to eq([ "Row 1", "Row 2" ])
    end
  end
end
