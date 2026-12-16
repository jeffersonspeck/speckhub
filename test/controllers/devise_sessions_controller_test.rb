require "test_helper"

class DeviseSessionsControllerTest < ActionDispatch::IntegrationTest
  test "authenticated user can sign out" do
    sign_in users(:member)

    delete destroy_user_session_url

    assert_response :see_other
  end

  test "authenticated user can sign out through Turbo" do
    sign_in users(:member)

    delete destroy_user_session_url, headers: { "Accept" => "text/vnd.turbo-stream.html, text/html, application/xhtml+xml" }

    assert_response :see_other
  end

  test "JSON sign out returns no content" do
    sign_in users(:member)

    delete destroy_user_session_url, as: :json

    assert_response :no_content
  end

  test "sign out is idempotent when the session is already closed" do
    delete destroy_user_session_url

    assert_response :see_other
  end
end