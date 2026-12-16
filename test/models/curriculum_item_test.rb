require "test_helper"

class CurriculumItemTest < ActiveSupport::TestCase
  test "any user can reference an ownerless company" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    item = users(:two).curriculum_items.new(title: "Curso qualquer", company: ownerless)

    assert_predicate item, :valid?
  end

  test "a user without any membership can still reference a company owned by someone else" do
    item = users(:two).curriculum_items.new(title: "Curso antigo de outra instituição", company: companies(:one))

    assert_predicate item, :valid?
  end

  test "an inactive company cannot be referenced" do
    inactive = Company.create!(name: "Instituto Inativo", active: false)
    item = users(:two).curriculum_items.new(title: "Curso qualquer", company: inactive)

    assert_not item.valid?
    assert_includes item.errors.attribute_names, :company
  end
end
