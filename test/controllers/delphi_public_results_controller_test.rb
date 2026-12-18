require "test_helper"

class DelphiPublicResultsControllerTest < ActionDispatch::IntegrationTest
  setup do
    owner = users(:one)
    @research_project = owner.research_projects.create!(title: "Projeto Delphi público")
    @study = @research_project.delphi_studies.create!(title: "Estudo com resultados públicos", scale_min: 1, scale_max: 5)
    @participant = @study.delphi_participants.create!(name: "Fulano de Tal", email: "fulano@example.com")
    @round = @study.delphi_rounds.create!
    @statement = @round.delphi_statements.create!(body: "Proposição consolidada")
    @round.open!
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: @participant, score: 4, comment: "Comentário do participante")
    @round.close!
  end

  test "a private study's results are not reachable without signing in" do
    get delphi_public_results_url(@study.public_token)

    assert_response :not_found
  end

  test "once made public, anyone can see individual responses without any participant identity" do
    @study.update!(results_public: true)

    get delphi_public_results_url(@study.public_token)

    assert_response :success
    assert_select "body" do |body|
      assert_match @statement.body, body.text
      assert_match(/Comentário do participante/, body.text)
      assert_no_match(/Fulano de Tal/, body.text)
      assert_no_match(/fulano@example.com/, body.text)
    end
  end

  test "respondents are identified only by number and their own qualifications, even when registered" do
    registered_user = users(:two)
    registered_participant = @study.delphi_participants.create!(name: registered_user.name, email: registered_user.email, user: registered_user,
                                                                  qualifications: "Doutor em Enfermagem")
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: registered_participant, score: 5)

    @study.update!(results_public: true)

    get delphi_public_results_url(@study.public_token)

    assert_response :success
    assert_select "body" do |body|
      assert_no_match registered_user.name, body.text
      assert_no_match(/Fulano de Tal/, body.text)
      assert_match(/Participante 1/, body.text)
      assert_match(/Participante 2/, body.text)
      assert_match(/Doutor em Enfermagem/, body.text)
    end
  end

  test "an unknown public token renders not found" do
    get delphi_public_results_url("token-invalido")

    assert_response :not_found
  end
end
