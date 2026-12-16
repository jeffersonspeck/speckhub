require "active_storage/service/gcs_service"

module ActiveStorage
  # The Rails GCS service, writing every blob under a folder of the bucket ("speck-hub/<key>"),
  # so this app shares the bucket with other projects without mixing files.
  # Used from config/storage.yml as `service: PrefixedGCS`.
  class Service::PrefixedGCSService < Service::GCSService
    def initialize(prefix:, **config)
      @prefix = prefix.to_s.delete_prefix("/").delete_suffix("/")
      super(**config)
    end

    def upload(key, io, **options) = super(path_for(key), io, **options)
    def download(key, &block) = super(path_for(key), &block)
    def download_chunk(key, range) = super(path_for(key), range)
    def update_metadata(key, **options) = super(path_for(key), **options)
    def delete(key) = super(path_for(key))
    def delete_prefixed(prefix) = super(path_for(prefix))
    def exist?(key) = super(path_for(key))
    def url_for_direct_upload(key, **options) = super(path_for(key), **options)

    def compose(source_keys, destination_key, **options)
      super(source_keys.map { |key| path_for(key) }, path_for(destination_key), **options)
    end

    def path_for(key)
      @prefix.empty? ? key : "#{@prefix}/#{key}"
    end

    private

    def private_url(key, **options) = super(path_for(key), **options)
    def public_url(key, **options) = super(path_for(key), **options)
  end
end
