require "test_helper"

class CurriculumItemTypeSystemTest < ActiveSupport::TestCase
  test "system types cannot be deleted even when unused" do
    item_type = curriculum_item_types(:system_certificate)

    assert_not item_type.destroy
    assert CurriculumItemType.exists?(item_type.id)
  end

  test "custom unused types can be deleted" do
    item_type = CurriculumItemType.create!(name: "Tipo temporário", position: 50)

    assert item_type.destroy
    assert_not CurriculumItemType.exists?(item_type.id)
  end
end
