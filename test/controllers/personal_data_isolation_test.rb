require "test_helper"

class PersonalDataIsolationTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:member)
    @other_user = users(:no_company)

    @other_category = @other_user.journey_categories.create!(
      name: "Categoria privada de outro usu?rio",
      color: "#7c3aed",
      position: 1
    )
    @other_portfolio = @other_user.research_portfolios.create!(
      name: "Projeto privado de outro usu?rio"
    )
    @other_research = @other_user.research_projects.create!(
      title: "Pesquisa privada de outro usu?rio",
      journey_category: @other_category,
      research_portfolio: @other_portfolio
    )
    @other_curriculum = @other_user.curriculum_items.create!(
      title: "Curr?culo privado de outro usu?rio",
      journey_category: @other_category
    )
    @other_profile = @other_user.create_journey_profile!(
      slug: "perfil-isolado-outro-usuario",
      public: true,
      show_research: true,
      show_curriculum: true
    )
    @other_profile_link = @other_profile.profile_links.create!(
      profile_link_type: profile_link_types(:orcid),
      url: "https://orcid.org/0000-0002"
    )

    @own_portfolio = @user.research_portfolios.create!(name: "Projeto pr?prio para isolamento")
    @own_research = @user.research_projects.create!(title: "Pesquisa pr?pria para isolamento")
    @user.create_journey_profile!(
      slug: "perfil-proprio-isolamento",
      public: false,
      show_research: true,
      show_curriculum: true
    )

    sign_in @user
  end

  test "personal listings never render another user's records" do
    [
      journey_url,
      journey_categories_url,
      curriculum_items_url,
      research_projects_url,
      research_portfolios_url,
      my_profile_url
    ].each do |url|
      get url

      assert_response :success, url
      assert_not_includes response.body, @other_category.name, url
      assert_not_includes response.body, @other_curriculum.title, url
      assert_not_includes response.body, @other_research.title, url
      assert_not_includes response.body, @other_portfolio.name, url
    end

    get my_certificates_url

    assert_response :success
    assert_not_includes response.body, events(:two).name
    assert_not_includes response.body, event_participants(:two).name
  end

  test "another user's category cannot be edited reordered or removed" do
    original_name = @other_category.name

    assert_personal_record_hidden { get edit_journey_category_url(@other_category) }

    assert_personal_record_hidden do
      patch journey_category_url(@other_category), params: {
        journey_category: { name: "Categoria invadida", color: "#000000" }
      }
    end

    assert_personal_record_hidden { patch move_up_journey_category_url(@other_category) }
    assert_personal_record_hidden { delete journey_category_url(@other_category) }

    assert_equal original_name, @other_category.reload.name
  end

  test "another user's curriculum item cannot be read changed published or removed" do
    original_title = @other_curriculum.title

    assert_personal_record_hidden { get curriculum_item_url(@other_curriculum) }
    assert_personal_record_hidden { get edit_curriculum_item_url(@other_curriculum) }

    assert_personal_record_hidden do
      patch curriculum_item_url(@other_curriculum), params: {
        curriculum_item: { title: "Currículo invadido" }
      }
    end

    assert_personal_record_hidden do
      patch update_visibility_curriculum_item_url(@other_curriculum), params: {
        curriculum_item: { visibility: "public_record" }
      }
    end

    assert_personal_record_hidden { delete curriculum_item_url(@other_curriculum) }

    assert_equal original_title, @other_curriculum.reload.title
    assert @other_curriculum.visibility_private_record?
  end

  test "another user's research cannot be read changed linked or removed" do
    original_title = @other_research.title

    assert_personal_record_hidden { get research_project_url(@other_research) }
    assert_personal_record_hidden { get edit_research_project_url(@other_research) }

    assert_personal_record_hidden do
      patch research_project_url(@other_research), params: {
        research_project: { title: "Pesquisa invadida", research_portfolio_id: @own_portfolio.id }
      }
    end

    assert_personal_record_hidden do
      patch attach_research_research_portfolio_url(@own_portfolio), params: {
        research_project_id: @other_research.id
      }
    end

    assert_personal_record_hidden { delete research_project_url(@other_research) }

    assert_equal original_title, @other_research.reload.title
    assert_equal @other_portfolio, @other_research.research_portfolio
  end

  test "another user's project cannot be read changed linked or removed" do
    original_name = @other_portfolio.name

    assert_personal_record_hidden { get research_portfolio_url(@other_portfolio) }
    assert_personal_record_hidden { get edit_research_portfolio_url(@other_portfolio) }

    assert_personal_record_hidden do
      patch research_portfolio_url(@other_portfolio), params: {
        research_portfolio: {
          name: "Projeto invadido",
          research_project_ids: [@own_research.id]
        }
      }
    end

    assert_personal_record_hidden do
      patch attach_research_research_portfolio_url(@other_portfolio), params: {
        research_project_id: @own_research.id
      }
    end

    assert_personal_record_hidden { delete research_portfolio_url(@other_portfolio) }

    assert_equal original_name, @other_portfolio.reload.name
    assert_nil @own_research.reload.research_portfolio
  end

  test "another user's profile link cannot be changed through nested attributes" do
    original_url = @other_profile_link.url

    assert_personal_record_hidden do
      patch journey_profile_url, params: {
        journey_profile: {
          slug: "perfil-proprio-isolamento",
          profile_links_attributes: {
            "0" => { id: @other_profile_link.id, url: "https://example.com/invadido" }
          }
        }
      }
    end

    assert_equal original_url, @other_profile_link.reload.url
  end

  test "personal autocompletes never return another user's categories research or projects" do
    {
      "journey_categories" => @other_category.name,
      "research_projects" => @other_research.title,
      "research_portfolios" => @other_portfolio.name
    }.each do |resource, query|
      get autocomplete_url(resource: resource), params: { q: query }, as: :json

      assert_response :success
      assert_empty JSON.parse(response.body).fetch("results"), resource
    end
  end

  private

  def assert_personal_record_hidden
    sign_in @user
    yield
    assert_response :not_found
  end
end
