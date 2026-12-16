require "test_helper"

class CompanyTest < ActiveSupport::TestCase
  test "transfer_ownership! moves the creator and promotes the new owner's role" do
    company = companies(:one)
    new_owner = users(:member)

    company.transfer_ownership!(new_owner)

    assert_equal new_owner.id, company.reload.created_by
    membership = company.company_users.find_by(user: new_owner)
    assert_equal CompanyRole::OWNER_NAME, membership.company_role.name
    assert_predicate membership, :accepted?
  end

  test "transfer_ownership! rejects a user who is not an accepted member" do
    company = companies(:one)
    outsider = users(:two)

    assert_raises(ArgumentError) { company.transfer_ownership!(outsider) }
  end

  test "a company without an owner only requires a name" do
    company = Company.new(name: "Instituto Sem Dono")

    assert_predicate company, :valid?
  end

  test "a company requires the full details once it has an owner" do
    company = Company.new(name: "Instituto Com Dono", created_by: users(:one).id)

    assert_not company.valid?
    assert_includes company.errors.attribute_names, :email
    assert_includes company.errors.attribute_names, :document
  end

  test "creating an ownerless company sets up default roles but no membership" do
    company = Company.create!(name: "Instituto Sem Dono")

    assert_includes company.company_roles.pluck(:name), CompanyRole::SYSTEM_NAME
    assert_includes company.company_roles.pluck(:name), CompanyRole::OWNER_NAME
    assert_empty company.company_users
  end
end
