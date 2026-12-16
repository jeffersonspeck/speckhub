# Configuração e implantação

[← Voltar ao README](../../README.pt-BR.md) · [English](../configuration.md)

Toda a configuração vem de **variáveis de ambiente**. Em desenvolvimento elas são lidas de um arquivo `.env`
(copie o [`.env.example`](../../.env.example)); em produção, do `.env` do servidor (o Capistrano liga o
`shared/.env`) ou do ambiente do processo. **Nunca faça commit de valores reais.**

## Variáveis de ambiente

| Variável | Para quê | Observações |
| --- | --- | --- |
| `DB_USERNAME`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` | Banco de dados | Padrões: usuário do sistema, sem senha, `localhost`, `5432` |
| `DB_NAME_DEVELOPMENT`, `DB_NAME_TEST`, `DB_NAME_PRODUCTION` | Nomes dos bancos | Padrões: `graduate`, `graduate_test`, `graduate` |
| `DB_USERNAME_PRODUCTION`, `DB_PASSWORD_PRODUCTION` | Banco de produção | |
| `SECRET_KEY_BASE` ou `config/master.key` | Produção | Segredo do Rails; nunca faça commit do `master.key` |
| `APP_HOST` | Links nos e-mails | Domínio de produção |
| `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_DOMAIN`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_SSL`, `SMTP_STARTTLS` | Envio de e-mail | Produção |
| `RECAPTCHA_SITE_KEY`, `RECAPTCHA_SECRET_KEY` | Captcha do cadastro | Sem elas o captcha fica desligado |
| `GOOGLE_MAPS_API_KEY` | Mapa dos eventos | Restrinja a chave ao seu domínio no Google Cloud |
| `IPINFO_TOKEN` | Sugestão do país do telefone | Opcional |
| `GCS_KEYFILE`, `GCS_PROJECT`, `GCS_BUCKET`, `GCS_PREFIX` | Google Cloud Storage | Veja [armazenamento](modules/storage.md) |
| `DEPLOY_HOST` | Capistrano | Só na máquina de onde você faz o deploy |

## Produção com Capistrano

O projeto vem com Capistrano configurado (rbenv, Puma atrás do Nginx).

1. No servidor: Ruby 3.4.13 (rbenv), PostgreSQL, Nginx, ImageMagick.
2. Crie no servidor `shared/config/database.yml`, `shared/config/master.key` e `shared/.env` com as variáveis acima.
3. Na sua máquina, coloque `DEPLOY_HOST=<endereço do servidor>` no seu `.env` local.
4. Faça o deploy:

   ```bash
   bundle exec cap production deploy
   ```

## Produção com Docker

Há um `Dockerfile` (padrão do Rails 8). Passe as variáveis acima com `-e` ou um arquivo de ambiente e monte
volumes persistentes para `storage/` e `public/uploads/`, ou use o Google Cloud Storage.

## Checklist de segurança

- Mantenha `.env`, `config/master.key` e qualquer JSON de conta de serviço fora do git (já estão no `.gitignore`).
- Restrinja as chaves de API (Maps, reCAPTCHA) aos seus domínios.
- Troque qualquer segredo que já tenha sido commitado.
