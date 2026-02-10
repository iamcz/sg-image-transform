require "rails_helper"

RSpec.describe ImageFilterParser do
  describe ".parse" do
    it "parses all three filters" do
      result = described_class.parse("background=#033,format=jpg,width=600")
      expect(result).to eq(background: "#033", format: "jpg", width: 600)
    end

    it "parses width only" do
      expect(described_class.parse("width=400")).to eq(width: 400)
    end

    it "parses format only" do
      expect(described_class.parse("format=webp")).to eq(format: "webp")
    end

    it "parses background only with 6-digit hex" do
      expect(described_class.parse("background=#ff0000")).to eq(background: "#ff0000")
    end

    it "prepends # to background color if missing" do
      expect(described_class.parse("background=033")).to eq(background: "#033")
    end

    it "ignores unknown filters" do
      expect(described_class.parse("width=100,unknown=foo")).to eq(width: 100)
    end

    it "ignores pairs with blank values" do
      expect(described_class.parse("width=,format=jpg")).to eq(format: "jpg")
    end

    it "returns empty hash for empty string" do
      expect(described_class.parse("")).to eq({})
    end

    it "returns empty hash for nil" do
      expect(described_class.parse(nil)).to eq({})
    end

    it "raises InvalidFilter for negative width" do
      expect { described_class.parse("width=-5") }.to raise_error(ImageFilterParser::InvalidFilter)
    end

    it "raises InvalidFilter for zero width" do
      expect { described_class.parse("width=0") }.to raise_error(ImageFilterParser::InvalidFilter)
    end

    it "raises InvalidFilter for width exceeding 10000" do
      expect { described_class.parse("width=10001") }.to raise_error(ImageFilterParser::InvalidFilter)
    end

    it "raises InvalidFilter for unsupported format" do
      expect { described_class.parse("format=bmp") }.to raise_error(ImageFilterParser::InvalidFilter)
    end

    it "raises InvalidFilter for invalid hex color" do
      expect { described_class.parse("background=#xyz") }.to raise_error(ImageFilterParser::InvalidFilter)
    end

    it "raises InvalidFilter for 4-digit hex color" do
      expect { described_class.parse("background=#abcd") }.to raise_error(ImageFilterParser::InvalidFilter)
    end

    it "raises InvalidFilter for 5-digit hex color" do
      expect { described_class.parse("background=#abcde") }.to raise_error(ImageFilterParser::InvalidFilter)
    end
  end
end
