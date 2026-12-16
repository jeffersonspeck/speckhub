require "test_helper"

class ResearchProjectTypesControllerTest < ActionDispatch::IntegrationTest
  test "admin creates and deactivates a project type" do
    sign_in users(:admin)
    get research_project_types_url
    assert_response :success


    assert_difference("ResearchProjectType.count") do
      post research_project_types_url, params: {
        research_project_type: { name: "Extensão", position: 3, active: true }
      }
    end

    project_type = ResearchProjectType.find_by!(name: "Extensão")
    assert_equal "extensao", project_type.code
    patch toggle_research_project_type_url(project_type)
    refute_predicate project_type.reload, :active?
  end

  test "master can create platform project types" do
    sign_in users(:master)

    assert_difference("ResearchProjectType.count") do
      post research_project_types_url, params: {
        research_project_type: { name: "Inovação", position: 4, active: true }
      }
    end
  end

  test "regular user cannot manage project types" do
    sign_in users(:member)
    get research_project_types_url

    assert_redirected_to painel_url
  end

  test "system project types cannot be deleted" do
    sign_in users(:admin)

    assert_no_difference("ResearchProjectType.count") do
      delete research_project_type_url(research_project_types(:research))
    end
  end
end
