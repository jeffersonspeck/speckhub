require "test_helper"

class MyProfileTest < ActionDispatch::IntegrationTest
  test "my profile shows only records marked as public" do
    user = users(:member)
    user.create_journey_profile!(slug: "minha-previa", public: false, show_research: true, show_curriculum: true)
    user.research_projects.create!(title: "Pesquisa visível", visibility: :public_record, status: :published)
    user.research_projects.create!(title: "Pesquisa pública em redação", visibility: :public_record, status: :writing)
    user.research_projects.create!(title: "Pesquisa privada", visibility: :private_record)
    user.curriculum_items.create!(title: "Curso visível", visibility: :public_record)
    user.curriculum_items.create!(title: "Curso privado", visibility: :private_record)
    sign_in user

    get my_profile_url

    assert_response :success
    assert_includes response.body, "Pesquisa visível"
    assert_includes response.body, "Curso visível"
    assert_not_includes response.body, "Pesquisa privada"
    assert_not_includes response.body, "Pesquisa pública em redação"
    assert_not_includes response.body, "Curso privado"
    assert_select "meta[name='robots'][content='noindex, nofollow']"
    assert_includes response.body, "Esta é a prévia do seu perfil"
  end

  test "my profile menu is available and the fixed new event shortcut is absent" do
    sign_in users(:admin)

    get painel_url

    assert_response :success
    assert_select "a[href='#{my_profile_path}']", text: /Meu perfil/
    assert_select ".topbar-quick-action", count: 0
  end
end
