# Institutions

[← Back to README](../../README.md) · [Português](../pt-BR/modules/institutions.md)

## What it does

Universities, labs, research groups and other organisations (`Company` in the code). Members join with a
role, and roles carry **fine-grained permissions** for each area of the institution.

## Screens

| Path | Purpose |
| --- | --- |
| `/companies` | Institutions you belong to; create a new one |
| `/companies/:id` | Institution page: events, certificates, radar, links, members |
| `/companies/:id/company_users` | Members and membership requests |
| `/companies/:id/company_roles` | Roles and their permission matrix |
| `/companies/:id/company_relationships` | Parent / child institutions (for example university → department) |
| `/instituicao/:slug` | Public institution page |

## Data model

- `Company` — name, acronym, logo (CarrierWave), public slug and SEO fields.
- `CompanyUser` — membership with a `CompanyRole`; can be requested by the user and accepted by the institution.
- `CompanyRole` + `CompanyRolePermission` — permissions per resource and action (view, list, edit…).
- `CompanyRelationship` — hierarchy between institutions.

## Rules

- `user.company_permission?(company, resource, action)` is the single check used by `Ability`.
- Requestable roles can be asked for by users; the others are assigned by managers.
- Several screens require a selected institution (`require_selected_company!`).

## Code map

- `app/controllers/compan*_controller.rb`, `public_company_profiles_controller.rb`
- `app/models/company*.rb`
