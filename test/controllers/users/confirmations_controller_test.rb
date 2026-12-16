require "test_helper"

class Users::ConfirmationsControllerTest < ActionDispatch::IntegrationTest
  def build_unconfirmed_user
    User.new(
      email: "nova-conta@example.com", password: "Password123!", password_confirmation: "Password123!",
      name: "Nova Conta", accepted_terms: true
    ).tap { |u| u.save!(validate: false) }
  end

  test "confirming with a fresh token activates the account" do
    user = build_unconfirmed_user
    raw_token = user.confirmation_token

    get user_confirmation_url(confirmation_token: raw_token)

    assert_redirected_to new_user_session_path
    assert user.reload.confirmed?
  end

  test "a token already consumed by a background prefetch still confirms successfully for the real click" do
    user = build_unconfirmed_user
    raw_token = user.confirmation_token

    # Simulates an email client (e.g. Apple Mail's Mail Privacy Protection) silently
    # visiting the link before the user ever clicks it themselves.
    get user_confirmation_url(confirmation_token: raw_token)
    assert user.reload.confirmed?

    get user_confirmation_url(confirmation_token: raw_token)

    assert_redirected_to new_user_session_path
    assert_equal "Sua conta foi confirmada com sucesso.", flash[:notice]
  end

  test "an invalid token still shows the normal error" do
    get user_confirmation_url(confirmation_token: "token-invalido")

    assert_response :success
    assert_match(/não é válido/, @response.body)
  end
end
