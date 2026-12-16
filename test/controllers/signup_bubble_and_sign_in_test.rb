require "test_helper"

class SignupBubbleAndSignInTest < ActionDispatch::IntegrationTest
  test "visitors see the create account bubble on Hub pages" do
    get hub_home_path

    assert_response :success
    assert_select ".signup-bubble[data-controller='signup-bubble'] a[href='#{new_user_registration_path}']"
  end

  test "the bubble is not shown on sign in, sign up or the personal Speck pages" do
    [new_user_session_path, new_user_registration_path, speck_home_path, speck_about_path].each do |path|
      get path
      assert_select ".signup-bubble", false, "bubble should not be on #{path}"
    end
  end

  test "signed in users do not see the bubble" do
    sign_in users(:one)
    get hub_home_path

    assert_select ".signup-bubble", false
  end

  test "sign in page has the modern layout with translated labels" do
    get new_user_session_path

    assert_response :success
    assert_select ".auth-card h1", I18n.t("app.auth.sign_in_title")
    assert_select "label[for='user_password']", I18n.t("app.auth.password_label")
    assert_select ".auth-input-toggle[data-action='password-visibility#toggle']"
    assert_select "a.auth-secondary[href='#{new_user_registration_path}']"
  end

  test "sign up page uses the new layout, starts with terms unchecked and shows the reCAPTCHA notice" do
    get new_user_registration_path

    assert_response :success
    assert_select ".auth-page-signup .auth-card h1", I18n.t("app.auth.sign_up_title")
    assert_select "fieldset.auth-section", 3
    assert_select "label[for='user_document_type']", I18n.t("app.auth.labels.document_type")
    assert_select "input#user_accepted_terms[type=checkbox]:not([checked])"
    assert_select ".recaptcha-notice a[href='https://policies.google.com/privacy']"
  end

  test "a failed captcha keeps the typed data and does not create the account" do
    controller_class = Users::RegistrationsController
    controller_class.class_eval { alias_method :__orig_verify_recaptcha, :verify_recaptcha; define_method(:verify_recaptcha) { |*| false } }

    assert_no_difference "User.count" do
      post user_registration_path, params: { user: { name: "Pessoa Captcha", email: "captcha@example.test", password: "secret123", password_confirmation: "secret123", accepted_terms: "1" } }
    end

    assert_response :unprocessable_entity
    assert_select ".alert-danger", /#{Regexp.escape(I18n.t("app.auth.captcha_failed"))}/
    assert_select "input#user_name[value='Pessoa Captcha']"
    assert_select "input#user_accepted_terms[checked]"
  ensure
    controller_class&.class_eval { alias_method :verify_recaptcha, :__orig_verify_recaptcha; remove_method :__orig_verify_recaptcha }
  end

  test "confirmation, unlock and password screens use the new account layout" do
    {
      new_user_confirmation_path => "confirmation",
      new_user_unlock_path => "unlock",
      new_user_password_path => "password_new",
      edit_user_password_path(reset_password_token: "token") => "password_edit"
    }.each do |path, screen|
      get path

      assert_response :success, path
      assert_select ".auth-page .auth-card h1", I18n.t("app.auth.screens.#{screen}.title")
      assert_select ".auth-card .auth-submit"
      assert_select ".auth-help a[href='#{new_user_session_path}']"
      assert_select ".card .logo", false
    end
  end

  test "an unknown e-mail on password recovery shows the error inside the new card" do
    post user_password_path, params: { user: { email: "ninguem@example.test" } }

    assert_response :unprocessable_entity
    assert_select ".auth-card #error_explanation li"
  end
end
