# Currículo

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/curriculum.md)

## O que faz

Um **currículo acadêmico** feito de itens — cursos, formações, prêmios, palestras, revisões, docência,
certificados — que podem aparecer no perfil público um a um.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/curriculum_items` | Lista compacta de itens, agrupada e com filtros |
| `/curriculum_items/new`, `/curriculum_items/:id` | Criar e ver um item, anexar documento, adicionar membros |
| `/curriculum_item_types` | Catálogo de tipos de item (admins) |

## Modelo de dados

- `CurriculumItem` — tipo, datas, instituição (`Company`), ligação opcional com um `Event` e um `Certificate`,
  `document` anexado, `visibility` (privado, só seguidores, público), prioridade.
- `CurriculumItemType` — catálogo (ícone, nome, ordem).
- `CurriculumItemMember` — outras pessoas envolvidas (por exemplo coorganizadores).

## Regras

- As participações do usuário em eventos são sugeridas na jornada e no currículo e podem virar itens com um clique (`source_event_participant`).
- O certificado ligado a um item pode ser público ou privado; certificados privados mostram um aviso no lugar do arquivo.
- Só itens públicos aparecem no perfil público.

## Mapa do código

- `app/controllers/curriculum_items_controller.rb`, `curriculum_item_types_controller.rb`
- `app/models/curriculum_item*.rb`
