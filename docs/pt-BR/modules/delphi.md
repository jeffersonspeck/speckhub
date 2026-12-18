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
- Quando o estudo termina, os links de resposta param de funcionar e mostram "Estudo encerrado". Isso vale depois de
  "Finalizar e consolidar estudo", ao arquivar, ou quando a última rodada permitida (`max_rounds`) é encerrada.
- **Modo de acompanhamento** (`hidden_from_researcher`), escolhido ao criar o estudo. *Aberto* (padrão): o pesquisador vê
  notas, comentários e estatísticas enquanto a rodada está aberta. *Oculto ao pesquisador*: convites e respostas seguem
  normalmente, mas notas, comentários, estatísticas e o PDF de uma rodada só aparecem depois que ela é encerrada; durante
  a rodada aparece apenas quem já concluiu. Depois que uma rodada abre no modo oculto, o estudo não volta a ser aberto.
- **Lembrete** ("Notificar quem não concluiu", na rodada e no estudo): envia e-mail a todo participante ativo que ainda não
  concluiu a rodada aberta. O prazo informado é o fim previsto da rodada; sem ele, o do estudo; sem nenhum, o e-mail não
  cita prazo. A rodada guarda quando foi o último envio e para quantos (`last_reminder_sent_at`, `last_reminder_count`).
- Quem já concluiu a rodada vê no portal uma confirmação de que respondeu, com data e hora do envio.

## Mapa do código

- `app/controllers/delphi_*_controller.rb`
- `app/models/delphi_*.rb`
- `app/services/delphi_study_pdf_exporter.rb`, `app/mailers/delphi_participant_mailer.rb`
