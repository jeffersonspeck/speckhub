require "test_helper"

class CurriculumItemTypesControllerTest < ActionDispatch::IntegrationTest
  test "admin can manage curriculum item types" do
    sign_in users(:admin)

    get curriculum_item_types_url
    assert_response :success
    assert_includes response.body, "Tipos de item do currículo"

    assert_difference "CurriculumItemType.count", 1 do
      post curriculum_item_types_url, params: {
        curriculum_item_type: { name: "Atividade de extensão", position: 10, active: true }
      }
    end

    item_type = CurriculumItemType.find_by!(name: "Atividade de extensão")
    assert_equal "atividade_de_extensao", item_type.code

    patch toggle_curriculum_item_type_url(item_type)
    assert_not item_type.reload.active?

    patch curriculum_item_type_url(item_type), params: {
      curriculum_item_type: { name: "Projeto de extensão", position: 11, active: true }
    }
    assert_equal "Projeto de extensão", item_type.reload.name

    assert_difference "CurriculumItemType.count", -1 do
      delete curriculum_item_type_url(item_type)
    end
  end

  test "regular user cannot access curriculum item type administration" do
    sign_in users(:member)

    get curriculum_item_types_url

    assert_redirected_to painel_url
    follow_redirect!
    assert_not_includes response.body, "Tipos de item do currículo"
  end

  test "type in use cannot be deleted" do
    item_type = curriculum_item_types(:external_certificate)
    users(:member).curriculum_items.create!(title: "Curso existente", curriculum_item_type: item_type)
    sign_in users(:admin)

    assert_no_difference "CurriculumItemType.count" do
      delete curriculum_item_type_url(item_type)
    end

    assert_redirected_to curriculum_item_types_url
    assert CurriculumItemType.exists?(item_type.id)
  end
end
