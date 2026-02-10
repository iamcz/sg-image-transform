class ImagesController < ApplicationController
  def show
    blob = find_blob!
    send_blob(blob)
  end

  def transform
    blob = find_blob!
    filters = ImageFilterParser.parse(params[:filters])

    blob.open do |tempfile|
      result = ImageTransformer.call(tempfile.path, **filters)
      content_type = Mime::Type.lookup_by_extension(filters[:format] || "png").to_s
      send_file result.path, type: content_type, disposition: :inline
    end
  end

  private

  def allow_browser(versions:, block:)
    # Images are served to any client, skip browser version check
  end

  def find_blob!
    ActiveStorage::Blob.find_by!(key: params[:key])
  rescue ActiveRecord::RecordNotFound
    raise ActionController::RoutingError, "Image not found"
  end

  def send_blob(blob)
    response.headers["Content-Type"] = blob.content_type
    response.headers["Content-Disposition"] = "inline"
    blob.download do |chunk|
      response.stream.write(chunk)
    end
  ensure
    response.stream.close
  end
end
