require "test_helper"

class LocalesControllerTest < ActionDispatch::IntegrationTest
  test "uses the browser language when no preference was saved" do
    get new_user_session_url, headers: { "Accept-Language" => "en-US,en;q=0.9" }

    assert_response :success
    assert_select "html[lang='en']"
    assert_includes response.body, "Welcome"
    assert_includes response.body, "Sign in"
  end

  test "uses Brazilian Portuguese for a Portuguese browser" do
    get new_user_session_url, headers: { "Accept-Language" => "pt-BR,pt;q=0.9,en;q=0.8" }

    assert_response :success
    assert_select "html[lang='pt-BR']"
    assert_includes response.body, "Bem-vindo"
    assert_includes response.body, "Entrar"
  end

  test "saved preference overrides the browser language" do
    sign_in users(:member)

    patch locale_url("en"), headers: { "HTTP_REFERER" => painel_url }
    assert_redirected_to painel_url

    get painel_url, headers: { "Accept-Language" => "pt-BR,pt;q=0.9" }
    assert_response :success
    assert_select "html[lang='en']"
    assert_includes response.body, "Educational management"
    assert_includes response.body, "Track your personal journey"
  end

  test "can switch back to Brazilian Portuguese" do
    sign_in users(:member)

    patch locale_url("en"), headers: { "HTTP_REFERER" => painel_url }
    patch locale_url("pt-BR"), headers: { "HTTP_REFERER" => painel_url }
    get painel_url

    assert_response :success
    assert_select "html[lang='pt-BR']"
    assert_includes response.body, "Gestão educacional"
  end

  test "renders master governance in English" do
    sign_in users(:master)
    patch locale_url("en"), headers: { "HTTP_REFERER" => platform_rules_url }

    get platform_rules_url

    assert_response :success
    assert_includes response.body, "Platform rules"
    assert_includes response.body, "Institution creation"
    assert_includes response.body, "Master access"
  end

  test "renders the event catalog in English" do
    sign_in users(:member)
    patch locale_url("en"), headers: { "HTTP_REFERER" => events_public_url }

    get events_public_url

    assert_response :success
    assert_includes response.body, "Available events"
    assert_includes response.body, "Public events published by any institution on the platform."
  end
  test "renders institutional and legal pages in English" do
    patch locale_url("en"), headers: { "HTTP_REFERER" => termosdeuso_url }

    get termosdeuso_url
    assert_response :success
    assert_includes response.body, "Terms of Use"
    assert_includes response.body, "Responsibility for Content"

    get politicadeprivacidade_url
    assert_response :success
    assert_includes response.body, "Privacy Policy"
    assert_includes response.body, "Personal Data Collection"

    get speck_about_url
    assert_response :success
    assert_includes response.body, "About me"
    assert_includes response.body, "doctoral researcher in Informatics"
  end
end
