# Radar

[← Back to README](../../README.md) · [Português](../pt-BR/modules/radar.md)

## What it does

A shared **calendar of conferences and journals** where researchers can submit work: dates, links,
templates and impact. Items can be personal, belong to an institution, or be shared publicly.

## Screens

| Path | Purpose |
| --- | --- |
| `/radar` | Personal and shared radar in a timeline/grid, with filters |
| `/radar/new`, `/radar/:id` | Create and view an item: submission, notification and camera-ready dates, URLs, templates |
| `/companies/:id/radar` | An institution's radar |
| Pin / subscribe | Pin an item to your radar or follow it to get reminders |

## Data model

- `RadarItem` — `kind`: event or journal; acronym, year, `submission_on`, `notification_on`, `camera_ready_on`, `starts_on`/`ends_on`,
  impact, URLs, image and template files; `parent` for editions of the same venue.
- `RadarPin`, `RadarSubscription` — per-user pin and follow.
- `RadarItemLink` — links a radar item to research projects submitted there.

## Rules

- Visibility: personal items are seen by their owner; institution items by its members; `shared_publicly` items by everyone.
- `RadarImport` copies a shared item (and its parent) into your radar without duplicating it (`identity_key`).
- The next relevant date (submission, notification, camera-ready, event) is highlighted on cards.

## Code map

- `app/controllers/radar_*_controller.rb`, `company_radar_items_controller.rb`
- `app/services/radar_import.rb`, `app/services/radar_layout.rb`
