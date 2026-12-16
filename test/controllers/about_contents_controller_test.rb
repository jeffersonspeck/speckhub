require "test_helper"

class AboutContentsControllerTest < ActionDispatch::IntegrationTest
  test "public page shows the default text in each language" do
    get about_us_url(locale: "pt-BR")
    assert_response :success
    assert_includes response.body, "gratuitas para todos os pesquisadores"

    get about_us_url(locale: "en")
    assert_includes response.body, "free for all researchers"
  end

  test "admin edits the text of both languages" do
    sign_in users(:admin)
    get edit_about_content_url
    assert_response :success

    patch about_content_url, params: { about_contents: {
      "pt-BR" => { title: "Quem somos", body: "<p>Texto novo</p>" }, "en" => { title: "Who we are", body: "<p>New text</p>" }
    } }
    assert_redirected_to edit_about_content_url

    get about_us_url(locale: "pt-BR")
    assert_select "h1", text: "Quem somos"
    assert_includes response.body, "Texto novo"
    get hub_home_url(locale: "en")
    assert_select "#about-us", text: /New text/
  end

  test "nothing is saved when one language is incomplete" do
    sign_in users(:admin)
    assert_no_difference("AboutContent.count") do
      patch about_content_url, params: { about_contents: {
        "pt-BR" => { title: "Quem somos", body: "<p>Texto</p>" }, "en" => { title: "", body: "" }
      } }
    end
    assert_response :unprocessable_entity
  end

  test "regular user cannot edit the text" do
    sign_in users(:member)
    get edit_about_content_url
    assert_redirected_to painel_url
  end
end
