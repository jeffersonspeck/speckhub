require "test_helper"

class ProfileLinkTypeTest < ActiveSupport::TestCase
  test "generates a stable code for custom types" do
    link_type = ProfileLinkType.create!(name: "Portfólio Científico", position: 10)

    assert_equal "portfolio_cientifico", link_type.code
  end

  test "default types cannot be deleted" do
    assert_no_difference("ProfileLinkType.count") do
      refute profile_link_types(:orcid).destroy
    end
  end
end
