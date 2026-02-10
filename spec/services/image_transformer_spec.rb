require "rails_helper"
require "vips"

RSpec.describe ImageTransformer do
  let(:source_path) { Rails.root.join("spec/fixtures/files/test_image.png").to_s }

  after do
    @result&.close!
  end

  describe ".call" do
    it "resizes image to specified width" do
      @result = described_class.call(source_path, width: 100)
      image = Vips::Image.new_from_file(@result.path)
      expect(image.width).to eq(100)
    end

    it "allows upscaling beyond original width" do
      @result = described_class.call(source_path, width: 400)
      image = Vips::Image.new_from_file(@result.path)
      expect(image.width).to eq(400)
    end

    it "maintains aspect ratio when resizing" do
      @result = described_class.call(source_path, width: 100)
      image = Vips::Image.new_from_file(@result.path)
      expect(image.height).to eq(75) # 200x150 -> 100x75
    end

    it "converts format to jpg" do
      @result = described_class.call(source_path, format: "jpg")
      expect(@result.path).to end_with(".jpg")
    end

    it "converts format to webp" do
      @result = described_class.call(source_path, format: "webp")
      expect(@result.path).to end_with(".webp")
    end

    it "flattens transparency with background color" do
      @result = described_class.call(source_path, background: "#ff0000")
      image = Vips::Image.new_from_file(@result.path)
      expect(image.has_alpha?).to be false
    end

    it "applies all transformations together" do
      @result = described_class.call(source_path, background: "#033", width: 100, format: "jpg")
      image = Vips::Image.new_from_file(@result.path)
      expect(image.width).to eq(100)
      expect(image.has_alpha?).to be false
    end

    it "returns original format when no transformations specified" do
      @result = described_class.call(source_path)
      expect(@result.path).to end_with(".png")
    end
  end
end
