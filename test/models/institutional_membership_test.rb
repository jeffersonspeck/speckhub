require "test_helper"

class InstitutionalMembershipTest < ActiveSupport::TestCase
  test "pending membership grants no access until accepted" do
    membership = CompanyUser.create!(
      company: companies(:one), user: users(:no_company), company_role: company_roles(:one_professor),
      status: :pending, initiated_by: :institution, requested_by: users(:one)
    )

    refute users(:no_company).reload.linked_to_company?(companies(:one))
    membership.accept!
    assert users(:no_company).reload.linked_to_company?(companies(:one))
  end

  test "role must belong to the membership institution" do
    membership = CompanyUser.new(
      company: companies(:one), user: users(:no_company), company_role: company_roles(:two_professor),
      status: :pending, initiated_by: :user
    )

    assert_not membership.valid?
    assert membership.errors.of_kind?(:company_role, :wrong_company)
  end

  test "new institutions receive the default role catalog" do
    company = Company.create!(
      creator: users(:one), name: "Instituição Nova", email: "nova@example.com", phone: "11999999999",
      address: "Rua Nova", city: "São Paulo", city_code: "3550308", zip_code: "01000000",
      province: "SP", country: "Brasil", document: "99999999000199", document_type: :cnpj
    )

    assert_equal CompanyRole::DEFAULT_NAMES, company.company_roles.requestable.ordered.pluck(:name)

    owner_membership = company.company_users.find_by!(user: users(:one))
    assert_predicate owner_membership, :accepted?
    assert_equal CompanyRole::OWNER_NAME, owner_membership.role
    assert_not_predicate owner_membership.company_role, :requestable?
  end

  test "accepted institution relationships cannot create cycles" do
    CompanyRelationship.create!(
      parent_company: companies(:one), child_company: companies(:two), requester_company: companies(:one), status: :accepted
    )
    reverse = CompanyRelationship.new(
      parent_company: companies(:two), child_company: companies(:one), requester_company: companies(:two), status: :accepted
    )

    assert_not reverse.valid?
    assert reverse.errors.of_kind?(:base, :cycle)
  end
end
