require "test_helper"

class DiscoverControllerTest < ActionDispatch::IntegrationTest
  test "discover shows current institutions and available people and institutions" do
    viewer = users(:member)
    membership = company_users(:member)
    profile = users(:two).create_journey_profile!(
      slug: "perfil-disponivel-descobrir",
      public: true
    )
    sign_in viewer

    get discover_url

    assert_response :success
    assert_includes response.body, membership.company.name
    assert_includes response.body, membership.role
    assert_select "form[action^='#{company_user_path(membership)}'][method='post']" do
      assert_select "input[name='_method'][value='delete']"
    end

    assert_select "a[href='#{new_membership_company_path(companies(:two), return_to: discover_path)}']", text: I18n.t("app.company_users.request_short")
    assert_select "form[action*='followable_type=Company']", minimum: 1

    assert_select "a[href='#{public_profile_path(profile.slug)}']", text: users(:two).name
    assert_select "form[action*='followable_type=User']", minimum: 1
  end

  test "institution invitation can be accepted or declined directly from discover" do
    invited_user = users(:no_company)
    invitation = CompanyUser.create!(
      company: companies(:one),
      user: invited_user,
      company_role: company_roles(:one_researcher),
      status: :pending,
      initiated_by: :institution,
      requested_by: users(:one)
    )
    sign_in invited_user

    get discover_url

    assert_response :success
    assert_includes response.body, I18n.t("membership_workspace.invitations")
    assert_includes response.body, invitation.company.name
    assert_select "form[action^='#{accept_company_user_path(invitation)}']", minimum: 1
    assert_select "form[action^='#{decline_company_user_path(invitation)}']", minimum: 1

    patch accept_company_user_url(invitation), params: { return_to: discover_path }

    assert_redirected_to discover_url
    assert_predicate invitation.reload, :accepted?

    get discover_url
    assert_select "form[action^='#{company_user_path(invitation)}'] input[name='_method'][value='delete']", minimum: 1
  end

  test "person can leave an accepted institution from discover" do
    membership = company_users(:member)
    sign_in membership.user

    assert_difference("CompanyUser.count", -1) do
      delete company_user_url(membership), params: { return_to: discover_path }
    end

    assert_redirected_to discover_url
    assert_not CompanyUser.exists?(membership.id)
  end

  test "own institution is identified and cannot be left as an ordinary membership" do
    owner = users(:one)
    membership = company_users(:one)
    sign_in owner

    get discover_url

    assert_response :success
    assert_includes response.body, I18n.t("journey.discover.owned_institution")
    assert_select "form[action^='#{company_user_path(membership)}'] input[name='_method'][value='delete']", count: 0
  end

  test "outgoing membership request shows waiting status and can be cancelled" do
    requester = users(:no_company)
    membership = CompanyUser.create!(
      company: companies(:one),
      user: requester,
      company_role: company_roles(:one_student),
      status: :pending,
      initiated_by: :user,
      requested_by: requester
    )
    sign_in requester

    get discover_url

    assert_response :success
    assert_includes response.body, I18n.t("app.company_users.awaiting_institution")
    assert_select "form[action^='#{company_user_path(membership)}']" do
      assert_select "input[name='_method'][value='delete']"
    end
    assert_select "a[href='#{new_membership_company_path(companies(:one))}']", count: 0
  end

  test "membership request started in discover returns to discover" do
    requester = users(:no_company)
    company = companies(:two)
    sign_in requester

    get new_membership_company_url(company, return_to: discover_path)

    assert_response :success
    assert_select "form[action='#{request_membership_company_path(company, return_to: discover_path)}']"

    assert_difference("CompanyUser.count") do
      post request_membership_company_url(company, return_to: discover_path), params: {
        company_user: { company_role_id: company_roles(:two_professor).id }
      }
    end

    assert_redirected_to discover_url
    membership = CompanyUser.find_by!(company: company, user: requester)
    assert_predicate membership, :awaiting_institution?
  end

  test "community dropdown keeps its title and uses discover as the internal item label" do
    sign_in users(:member)

    get discover_url

    assert_response :success
    assert_select ".sidebar-group-toggle", text: /#{Regexp.escape(I18n.t("platform_organization.navigation.community"))}/, minimum: 1
    assert_select ".sidebar-navigation a[href='#{discover_path}']", text: I18n.t("journey.discover.title"), count: 1
    assert_select ".sidebar-navigation a[href='#{discussions_path}']", count: 1
    assert_select ".sidebar-navigation a[href='#{timeline_path}']", count: 1
    assert_select ".sidebar-navigation a[href='#{events_public_path}']", count: 1
  end

  test "people card mixes followed and unfollowed profiles with the correct action" do
    viewer = users(:no_company)
    followed_person = users(:two)
    unfollowed_person = users(:member)
    followed_profile = followed_person.create_journey_profile!(slug: "pessoa-ja-seguida", public: true)
    unfollowed_profile = unfollowed_person.create_journey_profile!(slug: "pessoa-a-seguir", public: true)
    follow = viewer.follows.create!(followable: followed_person)
    sign_in viewer

    get discover_url

    assert_response :success
    assert_select "[data-public-people]" do
      assert_select "a[href='#{public_profile_path(followed_profile.slug)}']", text: followed_person.name
      assert_select "form[action='#{follow_path(follow)}'] input[name='_method'][value='delete']"
      assert_select "a[href='#{public_profile_path(unfollowed_profile.slug)}']", text: unfollowed_person.name
      assert_select "form[action*='followable_id=#{unfollowed_person.id}'][action*='followable_type=User']", minimum: 1
    end
  end
end
