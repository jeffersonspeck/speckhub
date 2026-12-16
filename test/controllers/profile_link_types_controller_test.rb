require "test_helper"

class ProfileLinkTypesControllerTest < ActionDispatch::IntegrationTest
  test "admin creates and deactivates a link type" do
    sign_in users(:admin)

    assert_difference("ProfileLinkType.count") do
      post profile_link_types_url, params: {
        profile_link_type: { name: "Academia.edu", icon_class: "fas fa-graduation-cap", position: 10, active: true }
      }
    end

    link_type = ProfileLinkType.find_by!(name: "Academia.edu")
    assert_equal "academia_edu", link_type.code
    patch toggle_profile_link_type_url(link_type)
    refute_predicate link_type.reload, :active?
  end

  test "master can create platform link types" do
    sign_in users(:master)

    assert_difference("ProfileLinkType.count") do
      post profile_link_types_url, params: {
        profile_link_type: { name: "Zenodo", icon_class: "fas fa-box-archive", position: 11, active: true }
      }
    end
  end

  test "regular user cannot manage link types" do
    sign_in users(:member)
    get profile_link_types_url

    assert_redirected_to painel_url
  end

  test "default link types cannot be deleted" do
    sign_in users(:admin)

    assert_no_difference("ProfileLinkType.count") do
      delete profile_link_type_url(profile_link_types(:orcid))
    end
  end
end
