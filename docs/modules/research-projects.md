# Research projects

[← Back to README](../../README.md) · [Português](../pt-BR/modules/research-projects.md)

## What it does

Tracks each piece of research **from idea to publication**: status, where it was submitted, who wrote it,
which institutions are involved, files, images and a log of updates. Projects can be grouped in
**portfolios** (for example a thesis made of several papers).

## Screens

| Path | Purpose |
| --- | --- |
| `/research_projects` | List with a search bar and filters (status, author, type, portfolio, category, ownership, visibility, dates). The last filters used are remembered in a cookie. |
| `/research_projects/:id` | Project page: details, contributors, institutions, updates and comments, files, radar links, Delphi studies |
| `/research_portfolios` | Portfolios, with the same search scheme |
| Import button + "?" | Bulk import from CSV/XLSX; the "?" opens the template description and a downloadable example (`public/modelos/modelo-importacao-pesquisas.csv`) |

## Data model

- `ResearchProject` — `status`: idea → researching → writing → submitted → approved → published (or rejected / archived);
  `visibility`: private, followers only, public; journal / event, DOI, dates (submission, acceptance, camera-ready…).
- `ResearchPortfolio` — groups projects; has a `ResearchProjectType`.
- `ResearchContributor` (polymorphic) — authors in order, with a `ContributorRole`; can be a registered user or just a name and e-mail;
  `status` pending / accepted / declined.
- `ResearchInstitution` (polymorphic) — links projects and portfolios to institutions (`Company`).
- `ResearchProjectUpdate` + `ResearchProjectUpdateComment` — a progress log with discussion.
- Files and images through Active Storage; rich-text images stored as `EditorImage` files.

## Rules

- A project is shown on a public profile only when it is **public and published** (`ResearchProject.publicly_listed`).
- Contributors receive an e-mail alert and can accept or decline; pending contributors are linked automatically when someone signs up with the same e-mail.
- Spreadsheet import runs through `ResearchProjects::SpreadsheetImporter`; the template is covered by a test.

## Code map

- `app/controllers/research_projects_controller.rb`, `research_portfolios_controller.rb`, `research_contributors_controller.rb`, `research_project_updates_controller.rb`
- `app/controllers/concerns/remembered_filters.rb`
- `app/services/research_projects/spreadsheet_importer.rb`, `app/services/research_contributors/link_pending_by_email.rb`
- `app/mailers/research_contributor_mailer.rb`, `research_project_update_mailer.rb`

## Ideas for contributors

- DOI / Crossref lookup to fill in metadata.
- BibTeX and RIS export.
