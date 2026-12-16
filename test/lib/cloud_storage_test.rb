require "test_helper"
require "cloud_storage"
require "active_storage/service/prefixed_gcs_service"

class CloudStorageTest < ActiveSupport::TestCase
  class FakeFile
    def initialize(log, key) = (@log, @key = log, key)
    def delete = @log << [:delete, @key]
    def exists? = (@log << [:exists, @key]) && true
  end

  class FakeBucket
    attr_reader :log
    def initialize = @log = []
    def create_file(_io, key, **) = @log << [:create, key]
    def file(key, **) = FakeFile.new(@log, key)
  end

  setup do
    @service = ActiveStorage::Service::PrefixedGCSService.new(prefix: "/speck-hub/", project: "projeto", credentials: {}, bucket: "balde")
    @bucket = FakeBucket.new
    bucket = @bucket
    @service.define_singleton_method(:bucket) { bucket }
  end

  test "every Active Storage key goes under the app folder" do
    assert_equal "speck-hub/abc123", @service.path_for("abc123")

    @service.upload("abc123", StringIO.new("x"))
    @service.exist?("abc123")
    @service.delete("abc123")

    assert_equal [[:create, "speck-hub/abc123"], [:exists, "speck-hub/abc123"], [:delete, "speck-hub/abc123"]], @bucket.log
  end

  test "is off without the GCS variables and keeps CarrierWave paths as they were" do
    with_env("GCS_KEYFILE" => "/srv/key.json", "GCS_PROJECT" => nil, "GCS_BUCKET" => "balde") do
      assert_not CloudStorage.enabled?
      assert_equal "uploads/user/photo/1", CloudStorage.uploads_path("uploads/user/photo/1")
    end
  end

  test "with the GCS variables it uses the given bucket and the app folder" do
    with_env("GCS_KEYFILE" => "/srv/web/key.json", "GCS_PREFIX" => nil, "GCS_BUCKET" => "balde", "GCS_PROJECT" => "projeto") do
      assert CloudStorage.enabled?
      assert_equal "balde", CloudStorage.bucket
      assert_equal "projeto", CloudStorage.project
      assert_equal "speck-hub/uploads/user/photo/1", CloudStorage.uploads_path("uploads/user/photo/1")
    end
  end

  test "with_local_file gives a local path, downloading files that are not on disk" do
    remote = Struct.new(:identifier, :file) do
      def blank? = false
      def read = "conteúdo remoto"
    end.new("logo.png", Struct.new(:path).new("speck-hub/uploads/company/logo/1/logo.png"))

    content = CloudStorage.with_local_file(remote) { |path| [File.extname(path), File.binread(path).force_encoding("UTF-8")] }

    assert_equal [".png", "conteúdo remoto"], content
  end

  test "uploaders keep their folders and share the switch" do
    assert_equal "uploads/user/photo/7", User.new(id: 7).photo.store_dir
    assert_equal "uploads/certificate_backgrounds/3", CertificateTemplate.new(id: 3).background_image.store_dir
    assert UserPhotoUploader < ApplicationUploader
  end

  private

  def with_env(values)
    previous = values.keys.to_h { |key| [key, ENV[key]] }
    values.each { |key, value| value.nil? ? ENV.delete(key) : ENV[key] = value }
    yield
  ensure
    previous.each { |key, value| value.nil? ? ENV.delete(key) : ENV[key] = value }
  end
end
