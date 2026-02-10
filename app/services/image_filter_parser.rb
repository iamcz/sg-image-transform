class ImageFilterParser
  ALLOWED_FILTERS = %w[background width format].freeze
  ALLOWED_FORMATS = %w[jpg jpeg png webp].freeze

  class InvalidFilter < StandardError; end

  def self.parse(filter_string)
    filters = {}

    filter_string.to_s.split(",").each do |pair|
      key, value = pair.split("=", 2)
      next if key.blank? || value.blank?
      next unless ALLOWED_FILTERS.include?(key)

      case key
      when "background"
        color = value.start_with?("#") ? value : "##{value}"
        raise InvalidFilter, "Invalid background color: #{value}" unless color.match?(/\A#(?:[0-9a-fA-F]{3}){1,2}\z/)
        filters[:background] = color
      when "width"
        width = value.to_i
        raise InvalidFilter, "Invalid width: #{value}" unless width > 0 && width <= 10_000
        filters[:width] = width
      when "format"
        raise InvalidFilter, "Invalid format: #{value}" unless ALLOWED_FORMATS.include?(value)
        filters[:format] = value
      end
    end

    filters
  end
end
