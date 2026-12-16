# Radar

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/radar.md)

## O que faz

Um **calendário compartilhado de eventos e periódicos** onde pesquisadores podem submeter trabalhos:
datas, links, templates e impacto. Os itens podem ser pessoais, de uma instituição ou compartilhados publicamente.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/radar` | Radar pessoal e compartilhado em linha do tempo/grade, com filtros |
| `/radar/new`, `/radar/:id` | Criar e ver um item: datas de submissão, notificação e versão final (camera-ready), URLs, templates |
| `/companies/:id/radar` | Radar de uma instituição |
| Fixar / acompanhar | Fixar o item no seu radar ou segui-lo para receber lembretes |

## Modelo de dados

- `RadarItem` — `kind`: evento ou periódico; sigla, ano, `submission_on`, `notification_on`, `camera_ready_on`, `starts_on`/`ends_on`,
  impacto, URLs, imagem e arquivos de template; `parent` para edições do mesmo evento.
- `RadarPin`, `RadarSubscription` — fixar e acompanhar, por usuário.
- `RadarItemLink` — liga o item aos projetos de pesquisa submetidos nele.

## Regras

- Visibilidade: itens pessoais só o dono vê; itens da instituição, seus membros; itens com `shared_publicly`, todos.
- `RadarImport` copia um item compartilhado (e o pai) para o seu radar sem duplicar (`identity_key`).
- A próxima data relevante (submissão, notificação, versão final, evento) aparece em destaque nos cards.

## Mapa do código

- `app/controllers/radar_*_controller.rb`, `company_radar_items_controller.rb`
- `app/services/radar_import.rb`, `app/services/radar_layout.rb`
