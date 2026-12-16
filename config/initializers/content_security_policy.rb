# Be sure to restart your server when you modify this file.
#
# Content Security Policy, in REPORT-ONLY mode for now: browsers log violations in the
# console but block nothing. The pages still have inline scripts and styles; once they are
# moved to Stimulus controllers / stylesheets (or given nonces), switch
# `content_security_policy_report_only` to false to enforce it.
# See https://guides.rubyonrails.org/security.html#content-security-policy-header

Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self, :https
    policy.base_uri    :self
    policy.form_action :self, :https
    policy.frame_ancestors :self
    policy.object_src  :none
    policy.font_src    :self, :https, :data
    policy.img_src     :self, :https, :data, :blob
    policy.media_src   :self, :https, :blob
    policy.connect_src :self, :https
    policy.frame_src   :self, :https
    policy.script_src  :self, :https
    policy.style_src   :self, :https
    policy.report_uri ENV["CSP_REPORT_URI"] if ENV["CSP_REPORT_URI"].present?
  end

  config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src]
  config.content_security_policy_report_only = true
end
