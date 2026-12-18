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
| `/importar-lattes`, `/importar-lattes/:id` | Lattes CV import: reads the public CV and opens the curation on a single screen |

## Data model

- `CurriculumItem` — type, dates, institution (`Company`), optional link to an `Event` and to a `Certificate`,
  attached `document`, `visibility` (private, followers only, public), priority.
- `CurriculumItemType` — catalogue (icon, name, order).
- `CurriculumItemMember` — other people involved (for example co-organisers).
- `LattesImport` — a Lattes CV that was read, with its entries in JSON and, for each one, destination, visibility, closest existing title and the record created.

## Rules

- Event participations of the user are suggested in the journey and the curriculum, and can be added as items in one click (`source_event_participant`).
- A certificate attached to an item can be public or private; private certificates show a note instead of the file.
- Only public items appear on the public profile.
- **Lattes import**: reads the public part of the CV (education, complementary education, positions, projects, publications, examining boards, supervisions, events and awards) through the `busca-cv-lattes.cnpq.br` API. On the curation screen each entry has a destination selector (do not import, research, or a curriculum item type) and a visibility selector; everything starts **private**. Titles similar to something the person already has (Dice coefficient over the normalized title) are flagged and, above 85%, start as “Do not import”. Bulk actions work per section and for everything. “Read again” keeps choices and what was already imported; nothing is imported twice.

## Code map

- `app/controllers/curriculum_items_controller.rb`, `curriculum_item_types_controller.rb`
- `app/models/curriculum_item*.rb`, `app/models/lattes_import.rb`
- `app/controllers/lattes_imports_controller.rb`, `app/services/lattes/` (client, parser, title matcher, importer)
- `app/javascript/controllers/lattes_curation_controller.js`
