require "test_helper"

class ProfileIndexingTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:member)
    @profile = @user.create_journey_profile!(
      slug: "perfil-indexavel", headline: "Pesquisadora", bio: "Pesquisa aplicada", public: true,
      show_research: true, show_curriculum: true
    )
  end

  test "public profile renders configured metadata" do
    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "title", text: "#{@user.name} | Speck Hub Educacional"
    assert_select "meta[name='description'][content='Pesquisadora Pesquisa aplicada']"
    assert_select "meta[name='robots'][content='index, follow']"
    assert_select "link[rel='canonical'][href='#{public_profile_url(@profile.slug)}']"
  end

  test "sitemap only lists published profiles when indexing is enabled" do
    users(:two).create_journey_profile!(slug: "perfil-privado", public: false)

    get sitemap_url(format: :xml)

    assert_response :success
    assert_includes response.body, public_profile_url(@profile.slug)
    assert_not_includes response.body, "perfil-privado"
  end

  test "disabled indexing removes profiles from sitemap and blocks profile path" do
    ProfileSeoSetting.current.update!(allow_indexing: false)

    get sitemap_url(format: :xml)
    assert_not_includes response.body, @profile.slug

    get robots_url(format: :text)
    assert_includes response.body, "Disallow: /p/"
  end
end
