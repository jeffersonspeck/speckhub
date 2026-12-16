# Public profiles and SEO

[← Back to README](../../README.md) · [Português](../pt-BR/modules/public-profiles.md)

## What it does

Gives each researcher and institution a **public, search-engine friendly page** that shows only what they
chose to publish.

## Screens

| Path | Purpose |
| --- | --- |
| `/p/:slug` | Researcher page: bio, links, published research (authors in order, venue, institution), public curriculum |
| `/p/:slug/trabalhos/:id` | Page of one published work |
| `/meu-perfil` | Preview of your own public page |
| `/instituicao/:slug` | Institution page |
| `/profile_seo_setting/edit` | Global SEO settings (admins) |
| `/sitemap.xml`, `/robots.txt` | Generated for search engines |

## Rules

- Research appears only when **public and published**; curriculum items only when **public**.
- Profile links are normalised by `PublicProfiles::ExternalLinks`.
- Page views are counted per profile.

## Code map

- `app/controllers/public_profiles_controller.rb`, `public_company_profiles_controller.rb`, `seo_controller.rb`
- `app/helpers/public_profiles_helper.rb`, `app/services/public_profiles/`
