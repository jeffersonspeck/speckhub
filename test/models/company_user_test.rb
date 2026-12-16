require "test_helper"

class CompanyUserTest < ActiveSupport::TestCase
  test "request_ownership! flags the membership without changing status or role" do
    company = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(company)
    membership = company.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user)

    membership.request_ownership!

    assert_predicate membership.reload, :requests_ownership?
    assert_predicate membership, :accepted?
    assert_equal system_role, membership.company_role
  end

  test "request_ownership! rejects a company that already has an owner" do
    membership = company_users(:member)

    assert_raises(ArgumentError) { membership.request_ownership! }
  end

  test "request_ownership! rejects a declined membership" do
    company = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(company)
    membership = company.company_users.create!(user: users(:two), company_role: system_role, status: :declined, initiated_by: :user)

    assert_raises(ArgumentError) { membership.request_ownership! }
  end

  test "approve_ownership! promotes the member to owner and clears the flag" do
    company = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(company)
    membership = company.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user, requests_ownership: true)

    membership.approve_ownership!

    assert_equal users(:two).id, company.reload.created_by
    assert_equal CompanyRole::OWNER_NAME, membership.reload.company_role.name
    assert_predicate membership, :accepted?
    assert_not membership.requests_ownership?
  end

  test "reject_ownership! only clears the flag" do
    company = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(company)
    membership = company.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user, requests_ownership: true)

    membership.reject_ownership!

    assert_not membership.reload.requests_ownership?
    assert_predicate membership, :accepted?
    assert_equal system_role, membership.company_role
    assert_nil company.reload.created_by
  end
end
