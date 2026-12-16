# Delphi studies

[← Back to README](../../README.md) · [Português](../pt-BR/modules/delphi.md)

## What it does

Runs **Delphi consensus studies** — a research method in which a panel of experts rates statements over
several rounds until they converge. Each study belongs to a research project.

## Screens

| Path | Purpose |
| --- | --- |
| `/research_projects/:id/delphi_studies/new` | Create a study: objective, variant, rating scale and legends, consensus threshold, maximum rounds, consent terms |
| `/research_projects/:id/delphi_studies/:id` | Manage participants and groups, rounds and statements; follow response rates; export PDF |
| `/delphi/:token` | **Participant portal** — no account needed: accept the terms, rate statements, suggest new ones |
| `/delphi/resultados/:token` | Public results page, when the researcher makes results public |

## Data model

- `DelphiStudy` — `variant`: classic, modified, policy, real-time, fuzzy; `status`: draft, in progress, completed, archived;
  scale (`scale_min`, `scale_max`, `scale_legends`), `consensus_threshold`, `max_rounds`, `stopping_criteria`.
- `DelphiParticipant` (+ `DelphiParticipantGroup`) — invited by e-mail, each with a private token; `status` invited / active / declined / removed.
- `DelphiRound` — numbered, `status` draft / open / closed, with instructions and the judgement question.
- `DelphiStatement` — seed or participant-suggested; carries over between rounds (`previous_statement`), with edit history (`DelphiStatementEdit`).
- `DelphiResponse` — a participant's rating and comment for a statement.

## Rules

- Per statement the platform computes median, interquartile range and agreement; consensus is reached when agreement ≥ the study threshold.
- Participants never see each other's identities unless the study enables it.
- Participant access is by token; registered users are linked automatically.

## Code map

- `app/controllers/delphi_*_controller.rb`
- `app/models/delphi_*.rb`
- `app/services/delphi_study_pdf_exporter.rb`, `app/mailers/delphi_participant_mailer.rb`
