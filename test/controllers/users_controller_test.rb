require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:admin)
    post select_company_url, params: { company_id: companies(:one).id }
  end

  test "index shows all platform users without an institution selector" do
    get users_url

    assert_response :success
    assert_select "form.company-selector-form", count: 0
    assert_includes response.body, users(:one).email
    assert_includes response.body, users(:member).email
    assert_includes response.body, users(:two).email
  end

  test "search applies to all platform users" do
    get users_url, params: { q: users(:two).email }

    assert_response :success
    assert_includes response.body, users(:two).email
    assert_not_includes response.body, users(:one).email
  end

  test "switching institution does not scope the platform user list" do
    post select_company_url, params: { company_id: companies(:two).id }
    get users_url

    assert_response :success
    assert_includes response.body, users(:two).email
    assert_includes response.body, users(:member).email
  end

  test "admin can update user data" do
    target = users(:member)

    patch user_url(target), params: { user: { name: "Nome alterado pelo admin" } }

    assert_redirected_to users_url
    assert_equal "Nome alterado pelo admin", target.reload.name
  end

  test "master can update user data" do
    sign_out users(:admin)
    sign_in users(:master)
    target = users(:member)

    patch user_url(target), params: { user: { name: "Nome alterado pelo master" } }

    assert_redirected_to users_url
    assert_equal "Nome alterado pelo master", target.reload.name
  end

  test "institution owner cannot update user data" do
    sign_out users(:admin)
    sign_in users(:one)
    target = users(:member)

    assert_no_changes -> { target.reload.name } do
      patch user_url(target), params: { user: { name: "Alteração indevida" } }
    end

    assert_redirected_to painel_url
  end

  test "global viewer cannot update user data" do
    sign_out users(:admin)
    sign_in users(:global_viewer)
    target = users(:member)

    assert_no_changes -> { target.reload.name } do
      patch user_url(target), params: { user: { name: "Alteração indevida" } }
    end

    assert_redirected_to painel_url
  end
end
