# Researcher journey

[← Back to README](../../README.md) · [Português](../pt-BR/modules/journey.md)

## What it does

The journey is the researcher's **home**: one page that brings together projects, portfolios,
curriculum items and deadlines, grouped in categories the researcher defines (for example
"PhD thesis", "Teaching", "Side projects").

## Screens

| Path | Purpose |
| --- | --- |
| `/journey` | Personal dashboard |
| `/journey_categories` | Create, rename, reorder and colour your categories |
| `/journey_profile/edit` | Bio, photo, headline and profile links (Lattes, ORCID, Google Scholar, GitHub…) |
| `/painel` | General panel with shortcuts and navigation favourites |

## Data model

- `JourneyProfile` — the researcher's presentation; has many `JourneyProfileLink`.
- `JourneyCategory` — user-defined grouping used by `ResearchProject` and `CurriculumItem`.
- `ProfileLinkType` — catalogue of link types (icon, URL pattern), managed by admins.
- `NavigationFavorite` — pinned menu items per user.

## Rules

- Everything in the journey is private to its owner; what appears publicly is decided per item (see [public profiles](public-profiles.md)).
- Categories can be reordered (`Reorderable` concern).

## Code map

- `app/controllers/journeys_controller.rb`, `journey_categories_controller.rb`, `journey_profiles_controller.rb`
- `app/views/journeys/`, `app/views/journey_profiles/`
