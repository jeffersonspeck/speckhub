# Base for every uploader: stores on disk or in the shared Google bucket (see lib/cloud_storage.rb),
# placing bucket files under the app's own folder. Subclasses say where with `upload_dir`.
class ApplicationUploader < CarrierWave::Uploader::Base
  storage CloudStorage.enabled? ? :fog : :file

  def store_dir
    CloudStorage.uploads_path(upload_dir)
  end

  # Every upload has an upper size limit; subclasses narrow the file types.
  def size_range
    1..20.megabytes
  end

  def upload_dir
    "uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end
end
