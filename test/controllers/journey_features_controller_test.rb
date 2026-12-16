require "test_helper"
require "tempfile"

class JourneyFeaturesControllerTest < ActionDispatch::IntegrationTest
  test "authenticated user can open every journey area" do
    sign_in users(:member)

    [journey_url, research_projects_url, curriculum_items_url, journey_categories_url, timeline_url, discover_url].each do |url|
      get url
      assert_response :success, url
    end
  end

  test "user can create a category and research linked to it" do
    sign_in users(:member)

    assert_difference "JourneyCategory.count", 1 do
      post journey_categories_url, params: { journey_category: { name: "Inteligência Artificial", color: "#4f46e5", position: 1 } }
    end
    category = JourneyCategory.order(:created_at).last

    assert_difference "ResearchProject.count", 1 do
      post research_projects_url, params: {
        research_project: {
          title: "Pesquisa aplicada", status: "writing", visibility: "public_record",
          journey_category_id: category.id, company_id: companies(:one).id
        }
      }
    end

    research = ResearchProject.order(:created_at).last
    assert_redirected_to research_project_url(research)
    assert_equal category, research.journey_category
    assert_equal users(:member), research.user
  end

  test "user orders journey categories with arrow controls" do
    user = users(:no_company)
    user.journey_categories.destroy_all
    first = user.journey_categories.create!(name: "Primeira", color: "#2563eb", position: 10)
    second = user.journey_categories.create!(name: "Segunda", color: "#4f46e5", position: 20)
    third = user.journey_categories.create!(name: "Terceira", color: "#7c3aed", position: 30)
    sign_in user

    get journey_categories_url

    assert_response :success
    assert_select "input[name='journey_category[position]']", count: 0
    assert_select "[data-journey-category-id='#{first.id}'] button[disabled][aria-label='Mover para cima']"
    assert_select "[data-journey-category-id='#{third.id}'] button[disabled][aria-label='Mover para baixo']"

    patch move_down_journey_category_url(first)

    assert_redirected_to journey_categories_url
    assert_equal [second, first, third], user.journey_categories.reload.reorder(:position, :name, :id).to_a

    patch move_up_journey_category_url(third)

    assert_redirected_to journey_categories_url
    assert_equal [second, third, first], user.journey_categories.reload.reorder(:position, :name, :id).to_a
    assert_equal [0, 1, 2], user.journey_categories.reorder(:position, :name, :id).pluck(:position)
  end

  test "journey forms and record pages render successfully" do
    user = users(:member)
    category = user.journey_categories.create!(name: "Ciência", color: "#2563eb", position: 1)
    research = user.research_projects.create!(title: "Pesquisa em andamento", journey_category: category, research_institutions_attributes: [{ company_id: companies(:one).id, position: 0 }])
    curriculum = user.curriculum_items.create!(title: "Curso externo", journey_category: category, company: companies(:one))
    sign_in user

    [
      edit_journey_profile_url,
      new_research_project_url,
      edit_research_project_url(research),
      research_project_url(research),
      new_curriculum_item_url,
      edit_curriculum_item_url(curriculum),
      curriculum_item_url(curriculum),
      edit_journey_category_url(category)
    ].each do |url|
      get url
      assert_response :success, url
    end
  end
  test "public profile only exposes records explicitly marked public" do
    user = users(:member)
    profile = user.create_journey_profile!(slug: "perfil-publico", public: true, show_research: true, show_curriculum: true)
    user.research_projects.create!(title: "Pesquisa pública", visibility: :public_record, status: :published)
    user.research_projects.create!(title: "Pesquisa pública em redação", visibility: :public_record, status: :writing)
    user.research_projects.create!(title: "Pesquisa privada", visibility: :private_record)
    user.curriculum_items.create!(title: "Certificado público", visibility: :public_record)
    user.curriculum_items.create!(title: "Certificado privado", visibility: :private_record)

    get public_profile_url(profile.slug)

    assert_response :success
    assert_includes response.body, "Pesquisa pública"
    assert_includes response.body, "Certificado público"
    assert_not_includes response.body, "Pesquisa privada"
    assert_not_includes response.body, "Pesquisa pública em redação"
    assert_not_includes response.body, "Certificado privado"
  end

  test "following a public person adds follower content to timeline" do
    followed = users(:two)
    followed.create_journey_profile!(slug: "pessoa-seguida", public: true)
    followed.research_projects.create!(title: "Pesquisa pública seguida", visibility: :public_record, research_institutions_attributes: [{ company_id: companies(:two).id, position: 0 }])
    sign_in users(:member)

    assert_difference "Follow.count", 1 do
      post follows_url, params: { followable_type: "User", followable_id: followed.id }, headers: { "HTTP_REFERER" => discover_url }
    end
    get timeline_url

    assert_response :success
    assert_includes response.body, "Pesquisa pública seguida"
  end

  test "approved event participant can add a system certificate to curriculum" do
    sign_in users(:two)

    assert_difference "CurriculumItem.count", 1 do
      post create_from_participant_curriculum_items_url(participant_id: event_participants(:two).id)
    end

    item = CurriculumItem.order(:created_at).last
    assert_redirected_to curriculum_items_url
    assert item.system_certificate?
    assert_equal event_participants(:two), item.source_event_participant
  end

  test "user can update curriculum visibility from the index" do
    user = users(:member)
    item = user.curriculum_items.create!(title: "Curso para publicar", visibility: :private_record)
    sign_in user

    get curriculum_items_url

    assert_response :success
    assert_select "form[action='#{update_visibility_curriculum_item_path(item)}'] select[name='curriculum_item[visibility]']"
    assert_select "a[href='#{edit_curriculum_item_path(item)}']"

    patch update_visibility_curriculum_item_url(item), params: {
      curriculum_item: { visibility: "public_record" }
    }

    assert_redirected_to curriculum_items_url
    assert item.reload.visibility_public_record?
  end

  test "editing a curriculum item returns to the management grid" do
    user = users(:member)
    item = user.curriculum_items.create!(title: "Curso original")
    sign_in user

    patch curriculum_item_url(item), params: {
      curriculum_item: { title: "Curso atualizado" }
    }

    assert_redirected_to curriculum_items_url
    assert_equal "Curso atualizado", item.reload.title
  end
  test "journey interface renders in English" do
    sign_in users(:member)
    patch locale_url("en"), headers: { "HTTP_REFERER" => journey_url }

    get journey_url

    assert_response :success
    assert_includes response.body, "My journey center"
    assert_not_includes response.body, "Translation missing"
  end
  test "user can open the spreadsheet importer and upload a CSV" do
    sign_in users(:member)
    get import_research_projects_url
    assert_response :success
    assert_includes response.body, "Publicado Redes Sociais"

    Tempfile.create(["research-import", ".csv"]) do |file|
      file.write("Título;Status;Tipo;Data da submissão\nPesquisa importada;Submetido;Resumo;11/08/2026\n")
      file.rewind
      upload = Rack::Test::UploadedFile.new(file.path, "text/csv", original_filename: "pesquisas.csv")

      assert_difference "ResearchProject.count", 1 do
        post import_research_projects_url, params: { file: upload, research_import: { visibility: "private_record" } }
      end
    end

    assert_redirected_to research_projects_url
    assert users(:member).research_projects.find_by!(title: "Pesquisa importada").submitted?
  end
end
