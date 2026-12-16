# Events and certificates

[← Back to README](../../README.md) · [Português](../pt-BR/modules/events-certificates.md)

## What it does

Institutions publish **events** (with sub-events), register participants and issue **PDF certificates**
designed in a visual editor. Anyone can check a certificate through its QR code.

## Screens

| Path | Purpose |
| --- | --- |
| `/companies/:id/events` | Manage an institution's events |
| `/events_public`, `/event_details/:id` | Public event list and page (with map) |
| `/events/:id/event_participants` | Participants, attachments, attendance; generate certificates |
| `/certificate_templates` | Visual certificate designer: background image, positioned elements |
| `/certificate_elements` | Catalogue of elements (name, event, hours, QR code, signatures…) |
| `/my-certificates` | Certificates received by the signed-in user |
| `/certificates/validate/:token` | Public validation page |

## Data model

- `Event` — belongs to a `Company`; `EventEvent` links events and sub-events.
- `EventParticipant` — participant data and JSON list of attachments (CarrierWave).
- `CertificateTemplate` — layout structure (JSON) and background image; `CertificateElement` — reusable pieces.
- `Certificate` — issued for an event with a template; unique validation token.

## Rules

- PDFs are rendered with Prawn (`PdfExportable`, `GridPdfExporter`); logos and backgrounds are fetched from storage when needed.
- Participants can add the event and its certificate to their curriculum.
- The validation page does not require sign-in.

## Code map

- `app/controllers/events_controller.rb`, `event_participants_controller.rb`, `certificate*_controller.rb`, `subevents_controller.rb`
- `app/services/grid_pdf_exporter.rb`, `app/controllers/concerns/pdf_exportable.rb`
