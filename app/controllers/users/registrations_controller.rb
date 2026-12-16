module Users
  class RegistrationsController < Devise::RegistrationsController
    # The sign-up form carries an invisible reCAPTCHA; check its answer before creating the account.
    before_action :check_recaptcha, only: :create

    def new
      build_resource(email: params[:email])
      yield resource if block_given?
      respond_with resource
    end

    private

    def check_recaptcha
      return if verify_recaptcha

      build_resource(sign_up_params)
      resource.validate
      resource.errors.add(:base, t("app.auth.captcha_failed"))
      clean_up_passwords(resource)
      set_minimum_password_length
      render :new, status: :unprocessable_entity
    end
  end
end
