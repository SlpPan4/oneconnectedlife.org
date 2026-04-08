require "rails_helper"

RSpec.describe "HellYesScale", type: :request do
  describe "GET /hell-yes-scale" do
    it "is reachable without authentication" do
      get hell_yes_scale_path
      expect(response).to have_http_status(:ok)
    end

    it "shows all six labels from the scale" do
      get hell_yes_scale_path
      HellYesScale::LABELS.each_value do |label|
        expect(response.body).to include(label)
      end
    end

    it "explains the origin and purpose" do
      get hell_yes_scale_path
      expect(response.body).to include("The Hell Yes Scale")
      expect(response.body).to include("Derek Sivers")
    end
  end
end
