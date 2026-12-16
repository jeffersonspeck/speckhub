# Jornada do pesquisador

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/journey.md)

## O que faz

A jornada é a **casa** do pesquisador: uma página que reúne projetos, portfólios, itens de currículo e
prazos, agrupados em categorias que o próprio pesquisador define (por exemplo "Tese", "Docência", "Projetos paralelos").

## Telas

| Caminho | Para quê |
| --- | --- |
| `/journey` | Painel pessoal |
| `/journey_categories` | Criar, renomear, ordenar e colorir categorias |
| `/journey_profile/edit` | Bio, foto, título e links do perfil (Lattes, ORCID, Google Acadêmico, GitHub…) |
| `/painel` | Painel geral com atalhos e favoritos de navegação |

## Modelo de dados

- `JourneyProfile` — apresentação do pesquisador; tem vários `JourneyProfileLink`.
- `JourneyCategory` — agrupamento definido pelo usuário, usado por `ResearchProject` e `CurriculumItem`.
- `ProfileLinkType` — catálogo de tipos de link (ícone, padrão de URL), mantido por admins.
- `NavigationFavorite` — itens de menu fixados por usuário.

## Regras

- Tudo na jornada é privado do dono; o que aparece publicamente é decidido item a item (veja [perfis públicos](public-profiles.md)).
- As categorias podem ser reordenadas (concern `Reorderable`).

## Mapa do código

- `app/controllers/journeys_controller.rb`, `journey_categories_controller.rb`, `journey_profiles_controller.rb`
- `app/views/journeys/`, `app/views/journey_profiles/`
