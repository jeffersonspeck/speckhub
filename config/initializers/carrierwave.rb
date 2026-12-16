require "cloud_storage"

# CarrierWave uploads (photos, logos, certificate backgrounds, participant files) follow the same
# switch as Active Storage: with the GCS_* variables they go to the bucket, otherwise to public/uploads.
if CloudStorage.enabled?
  require "fog/google"

  CarrierWave.configure do |config|
    config.storage = :fog
    config.fog_credentials = {
      provider: "Google",
      google_project: CloudStorage.project,
      google_json_key_location: CloudStorage.keyfile
    }
    config.fog_directory = CloudStorage.bucket
    # Private bucket: links are signed and expire.
    config.fog_public = false
    config.fog_authenticated_url_expiration = 1.hour.to_i
    config.fog_attributes = { cache_control: "private, max-age=3600" }
  end
end
