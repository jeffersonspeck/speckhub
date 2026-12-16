# File storage

[← Back to README](../../README.md) · [Português](../pt-BR/modules/storage.md)

## What it does

Stores every uploaded file. Two libraries are in use:

| Library | Used for |
| --- | --- |
| **Active Storage** | Research files and images, editor images, discussion attachments, curriculum documents, radar images and templates, supporter logos |
| **CarrierWave** | User photos, institution logos, certificate backgrounds, event participant attachments |

## Where files go

- **Default** — local disk (`storage/` and `public/uploads/`).
- **Google Cloud Storage** — when `GCS_KEYFILE`, `GCS_PROJECT` and `GCS_BUCKET` are set. All files are stored under
  the folder `GCS_PREFIX` (default `speck-hub/`), so one bucket can be shared with other applications.
  Files are private; links are signed and expire after one hour.

## Moving existing files to the bucket

```bash
RAILS_ENV=production DRY_RUN=1 bin/rails storage:to_google   # count only
RAILS_ENV=production bin/rails storage:to_google             # copy
```

The task copies what is missing and never deletes local files.

## Code map

- `lib/cloud_storage.rb` — the on/off switch and helpers
- `lib/active_storage/service/prefixed_gcs_service.rb` — Active Storage service with a folder prefix
- `config/initializers/carrierwave.rb`, `app/uploaders/application_uploader.rb`
- `lib/tasks/storage.rake`
