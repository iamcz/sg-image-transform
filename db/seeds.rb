# Load sample PNG images from db/sample_images/ directory.
# Place transparent PNG files there, then run: bin/rails db:seed
#
# Each image becomes an ActiveStorage::Blob. Use the printed key in URLs:
#   Original:    http://localhost:3000/<key>
#   Transformed: http://localhost:3000/cdn-cgi/image/background=%23033,format=jpg,width=600/<key>

sample_dir = Rails.root.join("db/sample_images")

if sample_dir.exist?
  Dir.glob(sample_dir.join("*.png")).each do |image_path|
    filename = File.basename(image_path)
    unless ActiveStorage::Blob.exists?(filename: filename)
      blob = ActiveStorage::Blob.create_and_upload!(
        io: File.open(image_path),
        filename: filename,
        content_type: "image/png"
      )
      puts "Created blob: #{blob.key} (#{filename})"
    end
  end
else
  puts "No sample_images directory found. Create db/sample_images/ and add PNG files."
  puts "Or load images manually in the console:"
  puts '  blob = ActiveStorage::Blob.create_and_upload!(io: File.open("path/to.png"), filename: "image.png", content_type: "image/png")'
  puts '  puts blob.key'
end
