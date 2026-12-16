<p align="center">
  <img src="public/img/speckhub_logo_card.svg" alt="Speck Hub" width="280">
</p>

# Speck Hub

**An open platform for researchers to plan, track, share and certify their academic work.**

[Leia em português](README.pt-BR.md)

[![Ruby](https://img.shields.io/badge/Ruby-3.4.13-CC342D?logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.1.1-D30001?logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14%2B-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Hotwire](https://img.shields.io/badge/Hotwire-Turbo%20%2B%20Stimulus-5CD8E5)](https://hotwired.dev/)
[![Bootstrap](https://img.shields.io/badge/Bootstrap-5.3-7952B3?logo=bootstrap&logoColor=white)](https://getbootstrap.com/)
[![Puma](https://img.shields.io/badge/Puma-6.6-555555)](https://puma.io/)
[![Devise](https://img.shields.io/badge/Auth-Devise%20%2B%20CanCanCan-2E7D32)](https://github.com/heartcombo/devise)
[![Storage](https://img.shields.io/badge/Storage-Active%20Storage%20%7C%20CarrierWave%20%7C%20GCS-4285F4?logo=googlecloud&logoColor=white)](docs/modules/storage.md)
[![PDF](https://img.shields.io/badge/PDF-Prawn-8E44AD)](https://github.com/prawnpdf/prawn)
[![i18n](https://img.shields.io/badge/i18n-English%20%7C%20Portugu%C3%AAs-0A7EA4)](config/locales)
[![Tests](https://img.shields.io/badge/tests-Minitest-success)](test)
[![License: PolyForm Noncommercial](https://img.shields.io/badge/License-PolyForm%20Noncommercial%201.0.0-blue)](LICENSE)
[![Open Science](https://img.shields.io/badge/Open-Science-F39C12)](#why-open)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](CONTRIBUTING.md)

---

## Why open

Research is a public good. Yet the tools researchers use to organise it — the projects in progress, the
journals they are aiming for, the co-authors, the panels of experts, the certificates of the events they
run — are usually closed, paid, or scattered across spreadsheets.

**Speck Hub** is an attempt to do the opposite: a **free, open and community-built** platform where
anyone can see how it works, run their own copy, adapt it to their lab or university, and give the
improvements back. If you believe science should be **open, free and accessible**, this project is for
you — whether you write Ruby, translate, design, test, or simply use it and tell us what is missing.

## What it does

- **Researcher journey** — a personal dashboard of everything you are working on, grouped by your own categories.
- **Research projects and portfolios** — from idea to publication, with co-authors, institutions, updates, files and a spreadsheet importer.
- **Radar** — a shared calendar of conferences and journals: submission, notification and camera-ready dates.
- **Delphi studies** — run expert consensus studies in rounds, with a participant portal and public results.
- **Curriculum** — an academic CV of courses, awards, talks and certificates, with per-item privacy.
- **Institutions** — organisations with roles, fine-grained permissions, memberships and their own public page.
- **Events and certificates** — events, sub-events, participants and PDF certificates you design visually, validated by QR code.
- **Community** — discussions, direct messages, follows, notifications, timeline and moderation.
- **Public profiles** — a clean, SEO-ready page per researcher and per institution showing only what they chose to publish.

## Modules

Each module has its own document explaining what it does, the screens, the models and the rules behind it.

| Module | What it covers |
| --- | --- |
| [Accounts and access](docs/modules/accounts.md) | Sign-up, sign-in, captcha, roles, languages, cookie consent |
| [Researcher journey](docs/modules/journey.md) | Personal dashboard, categories, profile links |
| [Research projects](docs/modules/research-projects.md) | Projects, portfolios, contributors, updates, import, filters |
| [Delphi studies](docs/modules/delphi.md) | Expert panels, rounds, statements, participant portal, results |
| [Radar](docs/modules/radar.md) | Conferences and journals, deadlines, pins, subscriptions |
| [Curriculum](docs/modules/curriculum.md) | CV items, types, members, documents, privacy |
| [Institutions](docs/modules/institutions.md) | Organisations, roles, permissions, memberships, relationships |
| [Events and certificates](docs/modules/events-certificates.md) | Events, participants, certificate designer, validation |
| [Community](docs/modules/community.md) | Discussions, messages, follows, notifications, reports |
| [Public profiles and SEO](docs/modules/public-profiles.md) | Researcher and institution pages, sitemap, robots |
| [Platform administration](docs/modules/administration.md) | Help content, rules, supporters, catalogues, short links |
| [File storage](docs/modules/storage.md) | Active Storage, CarrierWave, Google Cloud Storage |
| [Configuration and deployment](docs/configuration.md) | Environment variables, production, Capistrano |

## Tech stack

| Layer | Technology |
| --- | --- |
| Language | Ruby 3.4.13 |
| Framework | Ruby on Rails 8.1.1 |
| Database | PostgreSQL (`pg` 1.6) |
| Front-end | Hotwire (Turbo + Stimulus), Importmap, Bootstrap 5.3, Font Awesome, Dart Sass |
| Authentication / authorisation | Devise, CanCanCan, invisible reCAPTCHA |
| Files | Active Storage and CarrierWave + MiniMagick, optional Google Cloud Storage |
| Documents | Prawn and prawn-table (PDF), CSV/XLSX import |
| App server | Puma, behind Nginx in production |
| Deploy | Capistrano (rbenv + Puma) or the bundled Dockerfile |
| Background jobs | None yet — mail and PDFs run inline. A queue (Solid Queue or Sidekiq) is a welcome contribution. |
| Tests | Minitest (models, controllers, helpers, services, mailers, integration) |

## Getting started

Requirements: Ruby 3.4.13 (rbenv or asdf), PostgreSQL 14+ and ImageMagick. Node.js is **not** needed (assets use Importmap).

```bash
git clone https://github.com/jeffersonspeck/speckhub.git
cd speckhub
cp .env.example .env          # set at least DB_USERNAME / DB_PASSWORD
bundle install
bin/rails db:setup            # creates the database, loads the schema and the seeds
bin/rails server
```

Open <http://localhost:3000>. To make your first user an administrator:

```bash
bin/rails runner 'User.find_by!(email: "you@example.org").update!(role: :admin)'
```

Run the tests:

```bash
bin/rails test
```

Everything that talks to an outside service (e-mail, reCAPTCHA, Google Maps, cloud storage) is optional
and configured only through environment variables — see [configuration](docs/configuration.md).
**No keys are stored in this repository.**

## Contributing

Contributions of every size are welcome: bug reports, translations, documentation, design, tests and code.
Read [CONTRIBUTING.md](CONTRIBUTING.md) to get started. Good first steps:

1. Run the project locally and open an issue with anything that was confusing.
2. Pick an issue labelled `good first issue`.
3. Improve a translation in `config/locales/*.en.yml` or `*.pt-BR.yml`.

Please report security problems privately as described in [SECURITY.md](SECURITY.md).

## Authorship and maintenance

Speck Hub was created and is developed by **Jefferson Rodrigo Speck** — researcher, software developer and
university professor with more than 20 years of experience in technology.

- **PhD candidate in Informatics** at the Graduate Program in Informatics (PPGInf) of the Federal University
  of Paraná (UFPR), Curitiba, supervised by **Prof. Dr. Roberto Pereira** (PPGInf/UFPR) and co-supervised by
  **Prof. Dr. Clodis Boscarioli** (PPGComp/Unioeste).
- **MSc in Computer Science** from the Western Paraná State University (Unioeste).
- **Researcher at GTIE** — Research Group on Digital Technologies and Teaching (Unioeste), working at the
  intersection of Artificial Intelligence, Software Engineering and Computers in Education: knowledge
  modelling, ontologies, natural language processing and personalised educational systems.
- **Professor at Faculdade Donaduzzi**, teaching software development, software engineering and databases
  in the Software Engineering, Data Science, Artificial Intelligence and Systems Analysis and Development programmes.
- **Software developer** with experience in front-end, back-end, software architecture and databases, and
  managing partner of Speck Applications and TechCoop (Ruby on Rails, Python, Firebase).

His interdisciplinary background — degrees in Systems Analysis and Development, Accounting (Unioeste)
and Portuguese/English Language Teaching, plus specialisations in Data Science, Critical Literacy and Systems Analysis — shaped a platform
built around the everyday needs of researchers and teachers.

Speck Hub is **maintained by [TechCoop](https://techcoop.com.br/)** as a form of support for research.

## License

Speck Hub is released under the **[PolyForm Noncommercial License 1.0.0](LICENSE)**.

- You may **use, study, modify and share** it for any **noncommercial** purpose — personal use,
  research, teaching, universities, public institutions, charities and other noncommercial organisations.
- You may **not** use it for **commercial purposes**, such as selling it, offering it as a paid service,
  or using it inside a for-profit product.
- Keep the `Required Notice` lines of the [LICENSE](LICENSE) in any copy you distribute.

For commercial use, please get in touch with the author.

> Note: because it restricts commercial use, this is a *source-available* license rather than an
> OSI-approved open source license. It was chosen to keep the project free for science.
