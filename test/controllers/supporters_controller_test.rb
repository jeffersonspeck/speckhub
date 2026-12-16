require "test_helper"

class SupportersControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "admin registers a supporter that appears on the public home" do
    sign_in users(:admin)
    assert_difference("Supporter.count") do
      post supporters_url, params: { supporter: { name: "Instituto Alfa", url: "https://alfa.example", position: 0, active: true } }
    end
    assert_redirected_to supporters_url
    follow_redirect!
    assert_select "td", text: "Instituto Alfa"

    get hub_home_url
    assert_select "#supporters a[href='https://alfa.example']", text: "Instituto Alfa"

    patch toggle_supporter_url(Supporter.last)
    get hub_home_url
    assert_select "#supporters", count: 0
  end

  test "logo is shown on the home and can be removed" do
    sign_in users(:admin)
    png = Rack::Test::UploadedFile.new(StringIO.new("\x89PNG\r\n\x1A\n".b), "image/png", original_filename: "logo.png")
    post supporters_url, params: { supporter: { name: "Beta", logo: png, position: 0 } }
    supporter = Supporter.last
    assert_predicate supporter, :logo?

    get hub_home_url
    assert_select "#supporters img[alt=Beta]"

    perform_enqueued_jobs { patch supporter_url(supporter), params: { supporter: { name: "Beta", remove_logo: "1" } } }
    refute_predicate supporter.reload, :logo?
  end

  test "rejects unsafe addresses and unsupported logos" do
    sign_in users(:admin)
    file = Rack::Test::UploadedFile.new(StringIO.new("plain text"), "text/plain", original_filename: "logo.txt")
    assert_no_difference("Supporter.count") do
      post supporters_url, params: { supporter: { name: "Gama", url: "javascript:alert(1)", position: 0 } }
      assert_response :unprocessable_entity
      post supporters_url, params: { supporter: { name: "Gama", logo: file, position: 0 } }
      assert_response :unprocessable_entity
    end
  end

  test "master reorders supporters" do
    sign_in users(:master)
    first = Supporter.create!(name: "A", position: 0)
    second = Supporter.create!(name: "B", position: 1)
    patch move_up_supporter_url(second)
    assert_equal [second, first], Supporter.ordered.to_a
    assert_difference("Supporter.count", -1) { delete supporter_url(first) }
  end

  test "regular user cannot manage supporters" do
    sign_in users(:member)
    get supporters_url
    assert_redirected_to painel_url
    assert_no_difference("Supporter.count") { post supporters_url, params: { supporter: { name: "X", position: 0 } } }
  end
end
