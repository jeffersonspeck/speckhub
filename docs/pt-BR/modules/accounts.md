# Contas e acesso

[← Voltar ao README](../../../README.pt-BR.md) · [English](../../modules/accounts.md)

## O que faz

Permite criar conta, entrar, recuperar o acesso e escolher o idioma. Também decide **quem pode fazer o quê**
em toda a plataforma.

## Telas

| Caminho | Para quê |
| --- | --- |
| `/users/sign_up` | Cadastro com identificação, endereço (busca por CEP com alternativa via IBGE) e dados de acesso |
| `/users/sign_in` | Login |
| `/users/password/new`, `/users/confirmation/new`, `/users/unlock/new` | Recuperar senha, reenviar confirmação, desbloquear conta |
| `/users/edit` | Editar a própria conta |
| `/users` | Administração de usuários (admins) |

Visitantes não logados veem nas páginas do Hub um balão flutuante "Crie sua conta".

## Modelo de dados

- `User` — Devise (confirmação, bloqueio, recuperação), enum `role`: `admin`, `master`, `global_viewer`, `pay_user`, `user`.
- `accepted_terms` / `accepted_date` registram o aceite dos termos de uso.

## Regras

- A autorização fica em [`app/models/ability.rb`](../../../app/models/ability.rb) (CanCanCan). Admins gerenciam tudo; os demais
  recebem permissões por serem donos, colaboradores ou pelo papel na instituição.
- O cadastro é protegido por reCAPTCHA invisível, verificado no servidor. Sem as chaves `RECAPTCHA_*` a verificação é pulada (desenvolvimento e teste).
- O idioma é trocado pelo `LocalesController` e guardado em cookie; todos os textos ficam em `config/locales` (`en` e `pt-BR`).
- Um aviso de cookies registra a escolha do visitante.

## Mapa do código

- `app/controllers/users/` — controllers do Devise (cadastro, sessão, confirmação)
- `app/views/devise/` — telas de acesso e parciais compartilhadas
- `app/models/user.rb`, `app/models/ability.rb`

## Ideias para contribuir

- Login com ORCID (OAuth).
- Autenticação em dois fatores.
