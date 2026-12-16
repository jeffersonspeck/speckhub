require "test_helper"

class AbilityTest < ActiveSupport::TestCase
  test "global viewer can read records across companies but cannot mutate them" do
    ability = Ability.new(users(:global_viewer))

    [
      companies(:one),
      companies(:two),
      users(:one),
      events(:one),
      events(:two),
      event_participants(:one),
      certificates(:one),
      certificate_templates(:one),
      company_users(:member),
      links(:one)
    ].each do |record|
      assert ability.can?(:read, record), "expected read access to #{record.class.name}"
    end

    refute ability.can?(:create, Company.new)
    refute ability.can?(:update, events(:one))
    refute ability.can?(:destroy, event_participants(:one))
    refute ability.can?(:toggle_approval, event_participants(:one))
    refute ability.can?(:generate_certificate, event_participants(:two))
  end

  test "a member only gains institutional access once their role's permission is granted" do
    member = users(:member)

    refute Ability.new(member).can?(:update, company_users(:one))

    company_role_permissions(:one_organizer_company_users).update!(can_view: true, can_list: true, can_edit: true)

    ability = Ability.new(member)
    assert ability.can?(:update, company_users(:one))
    assert ability.can?(:list, CompanyUser.new(company: companies(:one)))
    refute ability.can?(:destroy, company_users(:one))
  end

  test "any accepted member keeps default read access to events, links and certificate templates" do
    ability = Ability.new(users(:member))

    assert ability.can?(:list, Event.new(company: companies(:one)))
    assert ability.can?(:list, Link.new(company: companies(:one)))
    assert ability.can?(:list, CertificateTemplate.new(company: companies(:one)))
    assert ability.can?(:update, links(:one))
    refute ability.can?(:list, CompanyRole.new(company: companies(:one)))
  end
end
