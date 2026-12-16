# Platform administration

[← Back to README](../../README.md) · [Português](../pt-BR/modules/administration.md)

## What it does

Tools for the people running an instance: contextual **help**, **platform rules**, the **about** page,
**supporters**, base **catalogues** and **short links with QR codes**.

## Screens

| Path | Purpose |
| --- | --- |
| `/help_contents` | Help texts per screen and language, shown in a widget (`/help/:key`) |
| `/platform_rules` | Rules and limits of the platform |
| `/about_content/edit` | Content of the "about us" page |
| `/supporters` | Supporters and partners shown on public pages |
| `/research_project_types`, `/contributor_roles`, `/curriculum_item_types`, `/profile_link_types` | Catalogues |
| `/links` | Short links with QR codes (`/qrcode/:token`) |
| `/hub`, `/speck`, `/about`, `/sobre-nos` | Public landing pages |

## Rules

- These screens are for admins (`role: admin`), except links, which institutions can manage.
- Catalogue items can be reordered and toggled active / inactive.

## Code map

- `app/controllers/help_contents_controller.rb`, `platform_rules_controller.rb`, `about_contents_controller.rb`, `supporters_controller.rb`,
  `links_controller.rb`, `static_pages_controller.rb`
