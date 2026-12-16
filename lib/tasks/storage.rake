namespace :storage do
  desc "Copies files already stored on disk to the Google bucket (Active Storage and CarrierWave). DRY_RUN=1 only counts."
  task to_google: :environment do
    require "cloud_storage"
    abort "Set GCS_KEYFILE, GCS_PROJECT and GCS_BUCKET first." unless CloudStorage.enabled?

    dry_run = ENV["DRY_RUN"].present?
    puts "#{dry_run ? "[DRY RUN] " : ""}Bucket #{CloudStorage.bucket}, folder #{CloudStorage.prefix}/"

    # Active Storage: copy each local blob and point it at the google service.
    local = ActiveStorage::Blob.services.fetch(:local)
    google = ActiveStorage::Blob.services.fetch(:google)
    copied = missing = 0
    ActiveStorage::Blob.where(service_name: "local").find_each do |blob|
      unless local.exist?(blob.key)
        missing += 1
        puts "  missing on disk: blob #{blob.id} (#{blob.filename})"
        next
      end
      copied += 1
      next if dry_run

      unless google.exist?(blob.key)
        local.open(blob.key, checksum: blob.checksum, verify: false) do |file|
          google.upload(blob.key, file, checksum: blob.checksum, content_type: blob.content_type)
        end
      end
      blob.update_columns(service_name: "google")
    end
    puts "Active Storage: #{copied} file(s) #{dry_run ? "to copy" : "copied"}, #{missing} missing on disk."

    # CarrierWave: same relative path, now under the app's folder in the bucket.
    require "google/cloud/storage"
    bucket = dry_run ? nil : Google::Cloud::Storage.new(project_id: CloudStorage.project, credentials: CloudStorage.keyfile).bucket(CloudStorage.bucket, skip_lookup: true)
    uploaded = absent = 0
    mounts = { User => [:photo], Company => [:logo], CertificateTemplate => [:background_image], EventParticipant => [:attachments] }
    mounts.each do |model, columns|
      columns.each do |column|
        # photo/logo/background are text columns; participant attachments are a JSON list.
        scope = model.columns_hash[column.to_s].type == :json ? model.where("jsonb_array_length(#{column}::jsonb) > 0") : model.where.not(column => [nil, ""])
        scope.find_each do |record|
          Array(record.public_send(column)).each do |uploader|
            next if uploader.identifier.blank?

            dir = uploader.upload_dir
            source = Rails.public_path.join(dir, uploader.identifier)
            unless source.exist?
              absent += 1
              puts "  missing on disk: #{model.name} #{record.id} #{column} (#{source.relative_path_from(Rails.root)})"
              next
            end
            uploaded += 1
            next if dry_run

            key = File.join(CloudStorage.prefix, dir, uploader.identifier)
            bucket.create_file(source.to_s, key) unless bucket.file(key)
          end
        end
      end
    end
    puts "CarrierWave: #{uploaded} file(s) #{dry_run ? "to copy" : "copied"}, #{absent} missing on disk."
    puts "Local files were kept. Remove storage/ and public/uploads/ only after checking the site." unless dry_run
  end
end
