# Accounts and access

[← Back to README](../../README.md) · [Português](../pt-BR/modules/accounts.md)

## What it does

Lets people create an account, sign in, recover access and choose their language. It also decides
**who can do what** across the whole platform.

## Screens

| Path | Purpose |
| --- | --- |
| `/users/sign_up` | Sign-up with identity, address (CEP lookup with IBGE fallback) and access data |
| `/users/sign_in` | Sign-in |
| `/users/password/new`, `/users/confirmation/new`, `/users/unlock/new` | Recover password, resend confirmation, unlock account |
| `/users/edit` | Edit own account |
| `/users` | User administration (admins) |

Logged-out visitors on Hub pages see a floating "create your account" bubble.

## Data model

- `User` — Devise (confirmable, lockable, recoverable), `role` enum: `admin`, `master`, `global_viewer`, `pay_user`, `user`.
- `accepted_terms` / `accepted_date` record acceptance of the terms of use.

## Rules

- Authorisation lives in [`app/models/ability.rb`](../../app/models/ability.rb) (CanCanCan). Admins can manage everything;
  everyone else gets permissions from ownership, collaboration and institution roles.
- Sign-up is protected by invisible reCAPTCHA, verified on the server. Without `RECAPTCHA_*` keys the check is skipped (development and test).
- Language is switched by `LocalesController` and kept in a cookie; all text lives in `config/locales` (`en` and `pt-BR`).
- A cookie-consent banner records the visitor's choice.

## Code map

- `app/controllers/users/` — Devise controllers (registrations, sessions, confirmations)
- `app/views/devise/` — auth screens and shared shell partials
- `app/models/user.rb`, `app/models/ability.rb`

## Ideas for contributors

- ORCID sign-in (OAuth).
- Two-factor authentication.
