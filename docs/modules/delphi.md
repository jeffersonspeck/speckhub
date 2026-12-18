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
- Once the study is over, answer links stop working and show "Study closed". That happens after "consolidate study",
  on archiving, or when the last allowed round (`max_rounds`) is closed.
- **Follow-up mode** (`hidden_from_researcher`), chosen when creating the study. *Open* (default): the researcher sees
  ratings, comments and statistics while the round is open. *Hidden from the researcher*: invitations and answers work as
  usual, but a round's ratings, comments, statistics and PDF only show once it is closed; during the round only who has
  finished is shown. Once a round has opened in hidden mode, the study cannot go back to open.
- **Reminder** ("Notify who has not finished", on the round and study pages): e-mails every active participant who has not
  finished the open round. The deadline given is the round's estimated end; failing that, the study's; with neither, the
  e-mail names no deadline. The round records the last send and its count (`last_reminder_sent_at`, `last_reminder_count`).
- Participants who finished the round see a confirmation in the portal that they answered, with the date and time sent.

## Code map

- `app/controllers/delphi_*_controller.rb`
- `app/models/delphi_*.rb`
- `app/services/delphi_study_pdf_exporter.rb`, `app/mailers/delphi_participant_mailer.rb`
