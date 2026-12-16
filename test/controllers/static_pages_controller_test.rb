require "test_helper"

class StaticPagesControllerTest < ActionDispatch::IntegrationTest
  test "public home presents products and working certificate lookup" do
    get hub_home_url

    assert_response :success
    assert_includes response.body, I18n.t("public_home.products_title")
    assert_includes response.body, I18n.t("public_home.products.research.title")
    assert_select "form[action=?][method=post]", lookup_certificate_path
  end

  test "about page presents current academic profile" do
    get speck_about_url

    assert_response :success
    assert_includes response.body, "Jefferson Rodrigo Speck"
    assert_includes response.body, "0009-0009-3964-9185"
  end

  test "speck home is a researcher page in both languages" do
    get speck_home_url(locale: "pt-BR")
    assert_response :success
    assert_select "title", "Speck Applications"
    assert_select "link[rel=icon][href=?]", "/img/speck_icon.svg"
    assert_select "a[href=?]", "https://hub.speck.app.br/p/jeffersonspeck"
    assert_select "a[href=?] strong", "https://hub.speck.app.br", text: "Hub"
    assert_includes response.body, "Pesquisador, professor e desenvolvedor de software"

    get speck_home_url(locale: "en")
    assert_includes response.body, "Researcher, professor, and software developer"
  end

  test "about page follows the chosen language and links to the hub profile" do
    { "pt-BR" => "Sobre mim", "en" => "About me" }.each do |locale, heading|
      get speck_about_url(locale: locale)
      assert_includes response.body, heading
      assert_select "a[href=?]", "https://hub.speck.app.br/p/jeffersonspeck"
    end
  end

  test "terms and privacy follow the chosen language" do
    get termosdeuso_url(locale: "pt-BR")
    assert_select "html[lang=pt-BR]"
    pt_terms = response.body
    get termosdeuso_url(locale: "en")
    refute_equal pt_terms[/<main.*<\/main>/m], response.body[/<main.*<\/main>/m]
  end

  test "about page uses the new Speck Applications logo" do
    %w[pt-BR en].each do |locale|
      get speck_about_url(locale: locale)

      assert_response :success
      assert_select "img[src='/img/speck_applications.svg']"
      assert_select "img[src='/img/speck_logo_preta.svg']", count: 0
    end
  end
end
