require "rails_helper"

RSpec.describe "Images", type: :request do
  let(:blob) do
    ActiveStorage::Blob.create_and_upload!(
      io: Rails.root.join("spec/fixtures/files/test_image.png").open,
      filename: "test_image.png",
      content_type: "image/png"
    )
  end

  describe "GET /:key" do
    it "returns the original image" do
      get "/#{blob.key}"
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("image/png")
    end

    it "returns 404 for unknown key" do
      get "/nonexistentkey1234567890abcdefgh"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /cdn-cgi/image/:filters/:key" do
    it "applies width filter" do
      get "/cdn-cgi/image/width=100/#{blob.key}"
      expect(response).to have_http_status(:ok)
    end

    it "applies format conversion to jpg" do
      get "/cdn-cgi/image/format=jpg/#{blob.key}"
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("image/jpeg")
    end

    it "applies all filters together" do
      get "/cdn-cgi/image/background=%23ff0000,format=jpg,width=100/#{blob.key}"
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("image/jpeg")
    end

    it "returns 404 for unknown key" do
      get "/cdn-cgi/image/width=100/nonexistentkey1234567890abcdefgh"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /up (health check)" do
    it "still works and is not captured by image routes" do
      get "/up"
      expect(response).to have_http_status(:ok)
    end
  end
end
