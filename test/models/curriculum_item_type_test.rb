require "test_helper"

class CurriculumItemTypeTest < ActiveSupport::TestCase
  test "generates a stable unique code from the name" do
    first = CurriculumItemType.create!(name: "Ação comunitária", position: 20)
    second = CurriculumItemType.create!(name: "Acao comunitaria", position: 21)

    assert_equal "acao_comunitaria", first.code
    assert_equal "acao_comunitaria_2", second.code
  end

  test "inactive type is not offered as the default" do
    curriculum_item_types(:external_certificate).update!(active: false)

    assert CurriculumItemType.default_type.active?
  end
end
