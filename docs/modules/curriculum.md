# Curriculum

[← Back to README](../../README.md) · [Português](../pt-BR/modules/curriculum.md)

## What it does

An **academic CV** made of items — courses, degrees, awards, talks, reviews, teaching, certificates —
that can be shown on the public profile one by one.

## Screens

| Path | Purpose |
| --- | --- |
| `/curriculum_items` | Compact list of items, grouped and filterable |
| `/curriculum_items/new`, `/curriculum_items/:id` | Create and view an item, attach a document, add members |
| `/curriculum_item_types` | Item type catalogue (admins) |

## Data model

- `CurriculumItem` — type, dates, institution (`Company`), optional link to an `Event` and to a `Certificate`,
  attached `document`, `visibility` (private, followers only, public), priority.
- `CurriculumItemType` — catalogue (icon, name, order).
- `CurriculumItemMember` — other people involved (for example co-organisers).

## Rules

- Event participations of the user are suggested in the journey and the curriculum, and can be added as items in one click (`source_event_participant`).
- A certificate attached to an item can be public or private; private certificates show a note instead of the file.
- Only public items appear on the public profile.

## Code map

- `app/controllers/curriculum_items_controller.rb`, `curriculum_item_types_controller.rb`
- `app/models/curriculum_item*.rb`
