# Uploaded files (Active Storage and CarrierWave) can go to a Google Cloud Storage bucket,
# inside a folder of their own, so the bucket can be shared with other applications.
#
# Turned on when GCS_KEYFILE, GCS_PROJECT and GCS_BUCKET are set. Without them every
# environment writes to local disk.
#
#   GCS_KEYFILE  path to the service account JSON key
#   GCS_PROJECT  Google Cloud project id
#   GCS_BUCKET   bucket name
#   GCS_PREFIX   folder inside the bucket (default: "speck-hub")
module CloudStorage
  DEFAULT_PREFIX = "speck-hub".freeze

  module_function

  def keyfile = ENV["GCS_KEYFILE"].presence
  def project = ENV["GCS_PROJECT"].presence
  def bucket = ENV["GCS_BUCKET"].presence
  def prefix = ENV.fetch("GCS_PREFIX", DEFAULT_PREFIX).to_s.delete_prefix("/").delete_suffix("/")

  def enabled?
    keyfile.present? && project.present? && bucket.present?
  end

  # Path inside the bucket for a CarrierWave upload folder ("uploads/user/photo/1").
  def uploads_path(dir)
    enabled? ? File.join(prefix, dir) : dir
  end

  # Yields a local file path for an uploaded file, downloading it first when it lives in the bucket.
  # Needed by code that hands a path to Prawn or FastImage.
  def with_local_file(uploader)
    return if uploader.blank?

    local = uploader.file.respond_to?(:path) ? uploader.file.path.to_s : ""
    return yield(local) if local.present? && File.exist?(local)

    Tempfile.create(["upload", File.extname(uploader.identifier.to_s)], binmode: true) do |tmp|
      tmp.write(uploader.read)
      tmp.flush
      yield tmp.path
    end
  rescue StandardError => error
    Rails.logger.warn("CloudStorage.with_local_file failed: #{error.class}: #{error.message}")
    nil
  end
end
