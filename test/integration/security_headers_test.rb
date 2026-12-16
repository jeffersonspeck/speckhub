require "test_helper"

class SecurityHeadersTest < ActionDispatch::IntegrationTest
  test "pages keep Rails' protective headers and send a report-only CSP" do
    get hub_home_path

    assert_response :success
    assert_equal "SAMEORIGIN", response.headers["X-Frame-Options"]
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_equal "strict-origin-when-cross-origin", response.headers["Referrer-Policy"]
    assert_includes response.headers["Content-Security-Policy-Report-Only"], "object-src 'none'"
    assert_match %r{\Atext/html}, response.media_type
  end
end
