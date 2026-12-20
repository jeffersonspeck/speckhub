require "test_helper"

# Someone linked only to the parent project (e.g. a co-advisor of the doctorate) reads
# everything inside its research -- Delphi and reading circles included -- but acts on nothing.
class PortfolioReaderAccessTest < ActionDispatch::IntegrationTest
  setup do
    @owner = users(:one)
    @reader = users(:member)
    portfolio = @owner.research_portfolios.create!(name: "Doutorado com coorientador", research_project_type: ResearchProjectType.default_type)
    portfolio.research_contributors.create!(user: @reader).accept!
    @research = @owner.research_projects.create!(title: "Pesquisa do doutorado", research_portfolio: portfolio, visibility: :private_record)
    @study = @research.delphi_studies.create!(title: "Delphi do doutorado")
    @participant = @study.delphi_participants.create!(name: "Especialista", email: "especialista@example.com")
    @circle = @research.reading_circles.create!(title: "Roda do doutorado")
  end

  test "the research page lists Delphi and reading circles without the create buttons" do
    sign_in @reader
    get research_project_url(@research)

    assert_response :success
    assert_select "#delphi a[href='#{research_project_delphi_study_path(@research, @study)}']"
    assert_select "#rodas-de-leitura a[href='#{research_project_reading_circle_path(@research, @circle)}']"
    assert_select "a[href='#{new_research_project_reading_circle_path(@research)}']", count: 0
  end

  test "the Delphi study opens read-only" do
    sign_in @reader
    get research_project_delphi_study_url(@research, @study)

    assert_response :success
    assert_includes response.body, @participant.name
    assert_select "a[href='#{edit_research_project_delphi_study_path(@research, @study)}']", count: 0
    assert_select "#invite-participant-modal", count: 0
    assert_select "[data-copy-link-url-value]", count: 0
    assert_select "form[action='#{toggle_public_results_research_project_delphi_study_path(@research, @study)}']", count: 0
  end

  test "the reading circle opens read-only" do
    sign_in @reader
    get research_project_reading_circle_url(@research, @circle)

    assert_response :success
    assert_select "a[href='#{edit_research_project_reading_circle_path(@research, @circle)}']", count: 0
    assert_select "#invite-reading-participant-modal", count: 0
    assert_select "#close-circle-modal", count: 0
    assert_select "[data-copy-link-url-value]", count: 0
  end

  test "a Delphi round opens read-only and its actions are refused" do
    round = @study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição em rascunho")

    sign_in @reader
    get research_project_delphi_study_url(@research, @study)
    assert_select "a[href='#{research_project_delphi_study_delphi_round_path(@research, @study, round)}']", text: I18n.t("journey.research.delphi.rounds.view")

    sign_in @reader
    get research_project_delphi_study_delphi_round_url(@research, @study, round)
    assert_response :success
    assert_includes response.body, "Proposição em rascunho"
    assert_select "form[action='#{open_research_project_delphi_study_delphi_round_path(@research, @study, round)}']", count: 0
    assert_select "form[action='#{research_project_delphi_study_delphi_round_delphi_statement_path(@research, @study, round, statement)}']", count: 0
    assert_select "#edit-round-instructions-modal", count: 0
    assert_select "#new-statement-modal", count: 0

    [
      -> { patch open_research_project_delphi_study_delphi_round_url(@research, @study, round) },
      -> { post research_project_delphi_study_delphi_round_delphi_statements_url(@research, @study, round), params: { delphi_statement: { body: "Nova" } } },
      -> { delete research_project_delphi_study_delphi_round_delphi_statement_url(@research, @study, round, statement) }
    ].each do |request|
      sign_in @reader
      request.call
      assert_response :not_found
    end

    assert round.reload.draft?
    assert_equal [statement], round.delphi_statements.to_a
  end

  test "changes to Delphi and reading circles are refused" do
    [
      -> { patch research_project_delphi_study_url(@research, @study), params: { delphi_study: { title: "Mudado" } } },
      -> { post research_project_delphi_study_delphi_participants_url(@research, @study), params: { delphi_participant: { name: "Novo", email: "novo@example.com" } } },
      -> { post research_project_reading_circles_url(@research), params: { reading_circle: { title: "Nova roda" } } },
      -> { patch close_research_project_reading_circle_url(@research, @circle) }
    ].each do |request|
      sign_in @reader
      request.call
      assert_response :not_found
    end

    assert_equal "Delphi do doutorado", @study.reload.title
    assert_equal 1, @research.reading_circles.count
    assert @circle.reload.open?
  end

  test "someone outside the project still cannot open them" do
    sign_in users(:two)
    get research_project_delphi_study_url(@research, @study)
    assert_response :not_found

    sign_in users(:two)
    get research_project_reading_circle_url(@research, @circle)
    assert_response :not_found
  end
end
