class ImageTransformer
  def self.call(source_path, background: nil, width: nil, format: nil)
    pipeline = ImageProcessing::Vips.source(source_path)

    if background
      rgb = parse_hex_color(background)
      pipeline = pipeline.custom { |image|
        image.has_alpha? ? image.flatten(background: rgb) : image
      }
    end

    if width
      pipeline = pipeline.resize_to_fit(width, nil)
    end

    if format
      pipeline = pipeline.convert(format)
    end

    pipeline.call
  end

  private_class_method def self.parse_hex_color(hex)
    hex = hex.delete_prefix("#")
    hex = hex.chars.map { |c| c * 2 }.join if hex.length == 3
    [hex[0..1].to_i(16), hex[2..3].to_i(16), hex[4..5].to_i(16)]
  end
end
