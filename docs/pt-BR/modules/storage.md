# Armazenamento de arquivos

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/storage.md)

## O que faz

Guarda todos os arquivos enviados. Duas bibliotecas são usadas:

| Biblioteca | Usada para |
| --- | --- |
| **Active Storage** | Arquivos e imagens das pesquisas, imagens do editor, anexos de discussões, documentos do currículo, imagens e templates do radar, logos de apoiadores |
| **CarrierWave** | Fotos de usuários, logos de instituições, fundos de certificado, anexos de participantes de eventos |

## Para onde vão os arquivos

- **Padrão** — disco local (`storage/` e `public/uploads/`).
- **Google Cloud Storage** — quando `GCS_KEYFILE`, `GCS_PROJECT` e `GCS_BUCKET` estão definidos. Todos os arquivos ficam na
  pasta `GCS_PREFIX` (padrão `speck-hub/`), então um mesmo bucket pode ser compartilhado com outras aplicações.
  Os arquivos são privados; os links são assinados e expiram em uma hora.

## Levar os arquivos existentes para o bucket

```bash
RAILS_ENV=production DRY_RUN=1 bin/rails storage:to_google   # só conta
RAILS_ENV=production bin/rails storage:to_google             # copia
```

A tarefa copia o que falta e nunca apaga os arquivos locais.

## Mapa do código

- `lib/cloud_storage.rb` — liga/desliga e utilitários
- `lib/active_storage/service/prefixed_gcs_service.rb` — serviço do Active Storage com prefixo de pasta
- `config/initializers/carrierwave.rb`, `app/uploaders/application_uploader.rb`
- `lib/tasks/storage.rake`
