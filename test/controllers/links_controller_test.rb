require "test_helper"

class LinksControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }
    @link = links(:one)
  end

  test "owner can list company links" do
    get links_url

    assert_response :success
    assert_includes response.body, @link.original_url
  end

  test "owner can create company link" do
    assert_difference("Link.count") do
      post links_url, params: {
        link: {
          original_url: "https://example.com/new-link",
          use_redirect: true,
          created_by: users(:one).id
        }
      }
    end

    assert_redirected_to link_url(Link.order(:created_at).last)
  end

  test "owner can update company link" do
    patch link_url(@link), params: { link: { original_url: "https://example.com/updated" } }

    assert_redirected_to link_url(@link)
    assert_equal "https://example.com/updated", @link.reload.original_url
  end

  test "owner can destroy company link" do
    assert_difference("Link.count", -1) do
      delete link_url(@link)
    end

    assert_redirected_to links_url
  end
end
