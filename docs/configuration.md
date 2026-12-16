# Configuration and deployment

[← Back to README](../README.md) · [Português](pt-BR/configuration.md)

All configuration comes from **environment variables**. In development they are read from a `.env` file
(copy [`.env.example`](../.env.example)); in production from the server's `.env` (Capistrano links
`shared/.env`) or from the process environment. **Never commit real values.**

## Environment variables

| Variable | Needed for | Notes |
| --- | --- | --- |
| `DB_USERNAME`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` | Database | Defaults: current OS user, no password, `localhost`, `5432` |
| `DB_NAME_DEVELOPMENT`, `DB_NAME_TEST`, `DB_NAME_PRODUCTION` | Database names | Defaults: `graduate`, `graduate_test`, `graduate` |
| `DB_USERNAME_PRODUCTION`, `DB_PASSWORD_PRODUCTION` | Production database | |
| `SECRET_KEY_BASE` or `config/master.key` | Production | Rails secret; never commit `master.key` |
| `APP_HOST` | Links in e-mails | Production host name |
| `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_DOMAIN`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_SSL`, `SMTP_STARTTLS` | Sending e-mail | Production |
| `RECAPTCHA_SITE_KEY`, `RECAPTCHA_SECRET_KEY` | Sign-up captcha | Without them the captcha is off |
| `GOOGLE_MAPS_API_KEY` | Event maps | Restrict the key to your domain in Google Cloud |
| `IPINFO_TOKEN` | Phone country guess | Optional |
| `GCS_KEYFILE`, `GCS_PROJECT`, `GCS_BUCKET`, `GCS_PREFIX` | Google Cloud Storage | See [file storage](modules/storage.md) |
| `DEPLOY_HOST` | Capistrano | Only on the machine you deploy from |

## Production with Capistrano

The project ships a Capistrano setup (rbenv, Puma behind Nginx).

1. On the server: Ruby 3.4.13 (rbenv), PostgreSQL, Nginx, ImageMagick.
2. Create `shared/config/database.yml`, `shared/config/master.key` and `shared/.env` on the server with the variables above.
3. On your machine, put `DEPLOY_HOST=<server address>` in your local `.env`.
4. Deploy:

   ```bash
   bundle exec cap production deploy
   ```

## Production with Docker

A `Dockerfile` is included (Rails 8 default). Pass the variables above with `-e` or an env file and mount
persistent volumes for `storage/` and `public/uploads/`, or use Google Cloud Storage.

## Security checklist

- Keep `.env`, `config/master.key` and any service-account JSON out of git (already in `.gitignore`).
- Restrict API keys (Maps, reCAPTCHA) to your domains.
- Rotate any secret that was ever committed.
