require "rails_helper"

RSpec.describe "Images", type: :request do
  let(:blob) do
    ActiveStorage::Blob.create_and_upload!(
      io: Rails.root.join("spec/fixtures/files/J71447_1.png").open,
      filename: "J71447_1.png",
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
    def vips_image_from_response
      Vips::Image.new_from_buffer(response.body, "")
    end

    it "applies width filter" do
      get "/cdn-cgi/image/width=100/#{blob.key}"
      expect(response).to have_http_status(:ok)

      image = vips_image_from_response
      expect(image.width).to eq(100)
    end

    it "applies format conversion to jpg" do
      get "/cdn-cgi/image/format=jpg/#{blob.key}"
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("image/jpeg")

      # Verify the image is actually valid JPEG by loading it
      image = vips_image_from_response
      expect(image.width).to eq(2000)
    end

    it "applies background color filter" do
      get "/cdn-cgi/image/background=%23ff0000/#{blob.key}"
      expect(response).to have_http_status(:ok)

      image = vips_image_from_response
      expect(image.bands).to eq(3)
      pixel = image.getpoint(0, 0)
      expect(pixel).to eq([255.0, 0.0, 0.0])
    end

    it "applies all filters together" do
      get "/cdn-cgi/image/background=%2300ff00,format=png,width=100/#{blob.key}"
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("image/png")

      image = vips_image_from_response
      expect(image.width).to eq(100)
      pixel = image.getpoint(0, 0)
      expect(pixel).to eq([0.0, 255.0, 0.0])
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
