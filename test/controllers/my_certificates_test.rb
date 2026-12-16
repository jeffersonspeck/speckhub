require "test_helper"

class MyCertificatesTest < ActionDispatch::IntegrationTest
  test "user sees only certificates earned through approved participation" do
    sign_in users(:two)

    get my_certificates_url

    assert_response :success
    assert_includes response.body, events(:two).name
    refute_includes response.body, events(:one).name
    assert_select "a[href*='generate_certificate']", count: 1
  end

  test "master is redirected away from personal certificates" do
    sign_in users(:master)

    get my_certificates_url

    assert_redirected_to painel_url
  end
end
