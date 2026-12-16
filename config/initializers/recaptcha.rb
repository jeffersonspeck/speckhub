# reCAPTCHA keys come from the environment (see .env.example). Without them the
# widget is not rendered and verification is skipped in development and test.
Recaptcha.configure do |config|
  config.site_key = ENV["RECAPTCHA_SITE_KEY"]
  config.secret_key = ENV["RECAPTCHA_SECRET_KEY"]
end
