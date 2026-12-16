# Estudos Delphi

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/delphi.md)

## O que faz

Conduz **estudos Delphi de consenso** — método em que um painel de especialistas avalia afirmações ao longo
de várias rodadas até convergir. Cada estudo pertence a um projeto de pesquisa.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/research_projects/:id/delphi_studies/new` | Criar o estudo: objetivo, variante, escala e legendas, limiar de consenso, máximo de rodadas, termo de consentimento |
| `/research_projects/:id/delphi_studies/:id` | Gerenciar participantes e grupos, rodadas e afirmações; acompanhar taxas de resposta; exportar PDF |
| `/delphi/:token` | **Portal do participante** — sem precisar de conta: aceitar o termo, avaliar afirmações, sugerir novas |
| `/delphi/resultados/:token` | Página pública de resultados, quando o pesquisador libera |

## Modelo de dados

- `DelphiStudy` — `variant`: clássico, modificado, político, tempo real, fuzzy; `status`: rascunho, em andamento, concluído, arquivado;
  escala (`scale_min`, `scale_max`, `scale_legends`), `consensus_threshold`, `max_rounds`, `stopping_criteria`.
- `DelphiParticipant` (+ `DelphiParticipantGroup`) — convidado por e-mail, cada um com token próprio; `status` convidado / ativo / recusou / removido.
- `DelphiRound` — numerada, `status` rascunho / aberta / fechada, com instruções e a pergunta de julgamento.
- `DelphiStatement` — semente ou sugerida por participante; passa de uma rodada à outra (`previous_statement`), com histórico de edições (`DelphiStatementEdit`).
- `DelphiResponse` — nota e comentário de um participante para uma afirmação.

## Regras

- Para cada afirmação a plataforma calcula mediana, intervalo interquartil e concordância; há consenso quando a concordância ≥ o limiar do estudo.
- Participantes não veem a identidade uns dos outros, a menos que o estudo permita.
- O acesso do participante é por token; usuários cadastrados são vinculados automaticamente.

## Mapa do código

- `app/controllers/delphi_*_controller.rb`
- `app/models/delphi_*.rb`
- `app/services/delphi_study_pdf_exporter.rb`, `app/mailers/delphi_participant_mailer.rb`
