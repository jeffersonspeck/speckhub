# Eventos e certificados

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/events-certificates.md)

## O que faz

Instituições publicam **eventos** (com subeventos), registram participantes e emitem **certificados em PDF**
desenhados num editor visual. Qualquer pessoa confere um certificado pelo QR code.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/companies/:id/events` | Gerenciar os eventos da instituição |
| `/events_public`, `/event_details/:id` | Lista e página pública do evento (com mapa) |
| `/events/:id/event_participants` | Participantes, anexos, presença; gerar certificados |
| `/certificate_templates` | Editor visual de certificado: imagem de fundo, elementos posicionados |
| `/certificate_elements` | Catálogo de elementos (nome, evento, carga horária, QR code, assinaturas…) |
| `/my-certificates` | Certificados recebidos pelo usuário logado |
| `/certificates/validate/:token` | Página pública de validação |

## Modelo de dados

- `Event` — pertence a uma `Company`; `EventEvent` liga eventos e subeventos.
- `EventParticipant` — dados do participante e lista JSON de anexos (CarrierWave).
- `CertificateTemplate` — estrutura do layout (JSON) e imagem de fundo; `CertificateElement` — peças reutilizáveis.
- `Certificate` — emitido para um evento com um modelo; token único de validação.

## Regras

- Os PDFs são gerados com Prawn (`PdfExportable`, `GridPdfExporter`); logos e fundos são buscados no armazenamento quando preciso.
- Participantes podem adicionar o evento e o certificado ao currículo.
- A página de validação não exige login.

## Mapa do código

- `app/controllers/events_controller.rb`, `event_participants_controller.rb`, `certificate*_controller.rb`, `subevents_controller.rb`
- `app/services/grid_pdf_exporter.rb`, `app/controllers/concerns/pdf_exportable.rb`
