require "test_helper"

class PublicProfileLinksTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:no_company)
    @profile = @user.create_journey_profile!(slug: "perfil-com-links", public: true, show_links: true)
    @link = @profile.profile_links.create!(
      profile_link_type: profile_link_types(:orcid),
      label: "Meu ORCID",
      url: "https://orcid.org/0000-0001"
    )
  end

  test "shows configured links on a public profile" do
    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "a[href='#{@link.url}']", text: /Meu ORCID/
  end

  test "respects the profile link visibility setting" do
    @profile.update!(show_links: false)

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "a[href='#{@link.url}']", count: 0
  end
end
