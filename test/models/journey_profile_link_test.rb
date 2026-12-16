require "test_helper"

class JourneyProfileLinkTest < ActiveSupport::TestCase
  setup do
    @profile = users(:no_company).create_journey_profile!(slug: "perfil-links")
  end

  test "normalizes an address without protocol" do
    link = @profile.profile_links.create!(profile_link_type: profile_link_types(:orcid), url: "orcid.org/0000-0001")

    assert_equal "https://orcid.org/0000-0001", link.url
  end

  test "rejects duplicate types in the same profile" do
    @profile.profile_links.create!(profile_link_type: profile_link_types(:orcid), url: "https://orcid.org/0000-0001")
    duplicate = @profile.profile_links.new(profile_link_type: profile_link_types(:orcid), url: "https://orcid.org/0000-0002")

    refute duplicate.valid?
    assert duplicate.errors.added?(:profile_link_type_id, :taken, value: profile_link_types(:orcid).id)
  end

  test "rejects inactive types for new links" do
    link = @profile.profile_links.new(profile_link_type: profile_link_types(:inactive), url: "https://example.org/profile")

    refute link.valid?
    assert link.errors.added?(:profile_link_type, :inactive)
  end
end
