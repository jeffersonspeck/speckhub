require "test_helper"

class ResearchProjectsControllerTest < ActionDispatch::IntegrationTest
  test "editing keeps stored files, appends new ones and removes only the selected ones" do
    user = users(:member)
    project = user.research_projects.create!(title: "Com anexos")
    project.files.attach(io: StringIO.new("a"), filename: "a.txt")
    other = user.research_projects.create!(title: "Outra")
    other.files.attach(io: StringIO.new("o"), filename: "outra.txt")
    names = -> { ResearchProject.find(project.id).files.map { |file| file.filename.to_s }.sort }
    sign_in user

    patch research_project_url(project), params: { research_project: { title: "Novo título", files: [""] } }
    assert_equal %w[a.txt], names.call

    upload = Rack::Test::UploadedFile.new(StringIO.new("b"), "text/plain", original_filename: "b.txt")
    patch research_project_url(project), params: { research_project: { title: "Novo título", files: ["", upload] } }
    assert_equal %w[a.txt b.txt], names.call

    get edit_research_project_url(project)
    assert_select "input[name='research_project[remove_files][]']", 2

    patch research_project_url(project), params: { research_project: { title: "", files: [""], remove_files: [project.files.first.id] } }
    assert_response :unprocessable_entity
    assert_select "input[name='research_project[remove_files][]'][checked]", 1
    assert_equal %w[a.txt b.txt], names.call

    patch research_project_url(project), params: { research_project: { title: "Novo título", files: [""], remove_files: [project.files.first.id, other.files.first.id] } }
    assert_equal %w[b.txt], names.call
    assert_equal 1, ResearchProject.find(other.id).files.count
  end

  test "the owner records the deadlines after acceptance and sees them on the publication tab" do
    project = users(:member).research_projects.create!(title: "Artigo aprovado")
    sign_in users(:member)

    patch research_project_url(project), params: { research_project: { camera_ready_on: "2027-03-10", presentation_on: "2027-04-22" } }

    project.reload
    assert_equal Date.new(2027, 3, 10), project.camera_ready_on
    assert_equal Date.new(2027, 4, 22), project.presentation_on

    get edit_research_project_url(project)
    assert_select "input[type=date][name='research_project[camera_ready_on]']"
    assert_select "input[type=date][name='research_project[presentation_on]']"

    get research_project_url(project)
    assert_select "#research-show-publication dt", text: I18n.t("journey.research.fields.camera_ready_on")
    assert_select "#research-show-publication dt", text: I18n.t("journey.research.fields.presentation_on")
  end

  test "spreadsheet import links the chosen institution" do
    user = users(:member)
    sign_in user
    upload = Rack::Test::UploadedFile.new(StringIO.new("Título;Status\nImportada com instituição;Submetido\n"), "text/csv", original_filename: "pesquisas.csv")

    post import_research_projects_url, params: { file: upload, research_import: { company_id: companies(:one).id, visibility: "private_record" } }

    assert_redirected_to research_projects_url
    assert_equal [companies(:one)], user.research_projects.find_by!(title: "Importada com instituição").research_institutions.map(&:company)
  end

  test "user orders research projects with arrow controls instead of a visible number" do
    user = users(:member)
    user.research_projects.destroy_all
    first = user.research_projects.create!(title: "Primeira", priority: 30)
    second = user.research_projects.create!(title: "Segunda", priority: 20)
    third = user.research_projects.create!(title: "Terceira", priority: 10)
    sign_in user

    get research_projects_url

    assert_response :success
    assert_select "span.badge", text: "30", count: 0

    get edit_research_project_url(first)
    assert_response :success
    assert_select "input[name='research_project[priority]']", count: 0

    patch move_down_research_project_url(first)

    assert_redirected_to research_projects_url
    assert_equal [second, first, third], user.research_projects.reload.prioritized.to_a

    patch move_up_research_project_url(third)

    assert_redirected_to research_projects_url
    assert_equal [second, third, first], user.research_projects.reload.prioritized.to_a
  end

  test "index lists both owned and accepted-collaboration projects with distinct badges" do
    owner = users(:one)
    collaborator = users(:member)
    owned = collaborator.research_projects.create!(title: "Projeto próprio do colaborador")
    shared = owner.research_projects.create!(title: "Projeto compartilhado")
    shared.research_contributors.create!(user: collaborator).accept!
    pending_project = owner.research_projects.create!(title: "Projeto ainda pendente")
    pending_project.research_contributors.create!(user: collaborator)

    sign_in collaborator
    get research_projects_url

    assert_response :success
    assert_includes response.body, owned.title
    assert_includes response.body, shared.title
    assert_not_includes response.body, pending_project.title
  end

  test "show renders the Delphi section for the owner and for an accepted collaborator, but not for a pending one" do
    owner = users(:one)
    collaborator = users(:member)
    project = owner.research_projects.create!(title: "Projeto com Delphi compartilhado")
    project.delphi_studies.create!(title: "Estudo do projeto compartilhado")
    contributor = project.research_contributors.create!(user: collaborator)

    sign_in collaborator
    get research_project_url(project)
    assert_response :not_found

    contributor.accept!
    sign_in collaborator
    get research_project_url(project)
    assert_response :success
    assert_select "#delphi", count: 1

    sign_in owner
    get research_project_url(project)
    assert_response :success
    assert_select "#delphi", count: 1
  end

  test "a person linked only to the parent project reads its research but cannot act on it" do
    owner = users(:one)
    co_advisor = users(:member)
    portfolio = owner.research_portfolios.create!(name: "Doutorado compartilhado", research_project_type: ResearchProjectType.default_type)
    research = owner.research_projects.create!(title: "Pesquisa interna do doutorado", research_portfolio: portfolio, visibility: :private_record)
    outside = owner.research_projects.create!(title: "Pesquisa fora do doutorado", visibility: :private_record)
    link = portfolio.research_contributors.create!(user: co_advisor)

    sign_in co_advisor
    get research_project_url(research)
    assert_response :not_found

    link.accept!
    sign_in co_advisor
    get research_project_url(research)
    assert_response :success
    assert_select "#delphi", count: 1
    assert_select "form[action='#{research_project_updates_path(research)}']", count: 0

    sign_in co_advisor
    get research_project_url(outside)
    assert_response :not_found

    sign_in co_advisor
    post research_project_updates_url(research), params: { research_project_update: { title: "Tentativa" } }
    assert_response :not_found
    sign_in co_advisor
    get edit_research_project_url(research)
    assert_response :not_found
  end

  test "index filters by title, author, type, and date" do
    user = users(:member)
    user.research_projects.destroy_all
    matching = user.research_projects.create!(title: "Aprendizagem ativa", research_type: "Artigo")
    other = user.research_projects.create!(title: "Outro tema qualquer", research_type: "Resumo")
    sign_in user

    get research_projects_url(q: "aprendizagem")
    assert_includes response.body, matching.title
    assert_not_includes response.body, other.title

    get research_projects_url(type: "artigo")
    assert_includes response.body, matching.title
    assert_not_includes response.body, other.title

    get research_projects_url(author: user.name)
    assert_includes response.body, matching.title
    assert_includes response.body, other.title

    get research_projects_url(date_from: 1.day.from_now.to_date.to_s)
    assert_not_includes response.body, matching.title
  end

  test "the list remembers the last filters, keeps them per user and forgets them on clear" do
    user = users(:member)
    portfolio = user.research_portfolios.create!(name: "Doutorado", research_project_type: ResearchProjectType.default_type)
    match = user.research_projects.create!(title: "Ensino de IA", status: :writing, research_portfolio: portfolio)
    user.research_projects.create!(title: "Outra pesquisa", status: :idea)
    sign_in user

    get research_projects_url, params: { q: "Ensino", status: "all", research_portfolio_id: portfolio.id, author: "" }
    assert_response :success
    assert_select "h2 a", text: match.title
    assert_select "h2 a", text: "Outra pesquisa", count: 0
    assert_select ".research-search-count", "1"

    get research_projects_url
    assert_redirected_to research_projects_path(q: "Ensino", status: "all", research_portfolio_id: portfolio.id.to_s)

    sign_out user
    sign_in users(:one)
    get research_projects_url
    assert_response :success

    sign_out users(:one)
    sign_in user
    get research_projects_url(clear: 1)
    assert_response :success
    assert_select "h2 a", text: "Outra pesquisa"
    get research_projects_url
    assert_response :success
  end

  test "status is chosen in the search bar and ownership filter separates collaborations" do
    owner = users(:member)
    mine = owner.research_projects.create!(title: "Minha pesquisa", status: :writing)
    sign_in owner

    get research_projects_url, params: { q: "Minha", ownership: "mine" }
    assert_select "h2 a", text: mine.title
    assert_select "select#status option[value='published']"
    assert_select "a[href*='status=published']", false

    get research_projects_url, params: { ownership: "shared" }
    assert_select "h2 a", text: mine.title, count: 0
  end

  test "the list header has the projects button and the import template help" do
    sign_in users(:member)

    get research_projects_url

    assert_select ".page-heading a[href='#{research_portfolios_path}']"
    assert_select ".page-heading button[data-bs-target='#researchImportHelp']"
    assert_select "#researchImportHelp .import-help-table tbody tr", 12
    assert_select "#researchImportHelp a[href='/modelos/modelo-importacao-pesquisas.csv'][download]"
  end
end
