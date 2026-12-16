require "test_helper"

class ProfileSeoSettingsControllerTest < ActionDispatch::IntegrationTest
  test "admin can configure profile metadata and indexing" do
    sign_in users(:admin)

    get edit_profile_seo_setting_url
    assert_response :success
    assert_includes response.body, "SEO e indexação dos perfis"

    patch profile_seo_setting_url, params: {
      profile_seo_setting: {
        site_name: "Portal Acadêmico",
        title_template: "%{name} - %{site_name}",
        description_template: "%{headline} %{bio}",
        keywords: "pesquisa, currículo",
        google_site_verification: "google-token",
        allow_indexing: false
      }
    }

    setting = ProfileSeoSetting.current.reload
    assert_redirected_to edit_profile_seo_setting_url
    assert_equal "Portal Acadêmico", setting.site_name
    assert_equal "google-token", setting.google_site_verification
    assert_not setting.allow_indexing?
  end

  test "regular user cannot configure profile SEO" do
    sign_in users(:member)

    get edit_profile_seo_setting_url

    assert_redirected_to painel_url
  end
end
