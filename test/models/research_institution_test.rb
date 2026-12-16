require "test_helper"

class ResearchInstitutionTest < ActiveSupport::TestCase
  test "any user can reference an ownerless company" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    project = users(:two).research_projects.create!(title: "Pesquisa qualquer")
    institution = project.research_institutions.new(company: ownerless, position: 0)

    assert_predicate institution, :valid?
  end

  test "a user without any membership can still reference a company owned by someone else" do
    project = users(:two).research_projects.create!(title: "Pesquisa antiga de outra instituição")
    institution = project.research_institutions.new(company: companies(:one), position: 0)

    assert_predicate institution, :valid?
  end

  test "an inactive company cannot be referenced" do
    inactive = Company.create!(name: "Instituto Inativo", active: false)
    project = users(:two).research_projects.create!(title: "Pesquisa qualquer")
    institution = project.research_institutions.new(company: inactive, position: 0)

    assert_not institution.valid?
    assert_includes institution.errors.attribute_names, :company
  end
end
