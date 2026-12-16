require "test_helper"

class DelphiStatementTest < ActiveSupport::TestCase
  def build_round(consensus_threshold: 70)
    user = users(:one)
    research_project = user.research_projects.create!(title: "Projeto Delphi")
    study = research_project.delphi_studies.create!(title: "Estudo", consensus_threshold: consensus_threshold)
    study.delphi_rounds.create!
  end

  def add_participant(study, suffix)
    study.delphi_participants.create!(name: "Especialista #{suffix}", email: "especialista#{suffix}@example.com")
  end

  test "compute_statistics! derives mean, median, iqr and consensus from scored responses" do
    round = build_round(consensus_threshold: 60)
    statement = round.delphi_statements.create!(body: "Proposição avaliada")
    study = round.delphi_study
    scores = [2, 4, 4, 5]
    scores.each_with_index do |score, index|
      participant = add_participant(study, index)
      DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: score)
    end

    statement.compute_statistics!

    assert_in_delta 3.75, statement.mean_score, 0.01
    assert_in_delta 4.0, statement.median_score, 0.01
    assert_in_delta 0.75, statement.iqr, 0.01
    assert_in_delta 75.0, statement.percent_agreement, 0.01
    assert statement.consensus_reached?
  end

  test "compute_statistics! leaves consensus false when no response has a score" do
    round = build_round
    statement = round.delphi_statements.create!(body: "Sem respostas")

    statement.compute_statistics!

    assert_nil statement.mean_score
    assert_not statement.consensus_reached?
  end

  test "statistics scoped to participant_ids only considers that group's responses" do
    round = build_round
    statement = round.delphi_statements.create!(body: "Proposição com grupos")
    study = round.delphi_study
    group_a = study.delphi_participant_groups.create!(name: "Grupo A")
    participant_a1 = add_participant(study, "a1").tap { |p| p.update!(delphi_participant_group: group_a) }
    participant_a2 = add_participant(study, "a2").tap { |p| p.update!(delphi_participant_group: group_a) }
    participant_b = add_participant(study, "b")
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant_a1, score: 5)
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant_a2, score: 5)
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant_b, score: 1)

    overall = statement.statistics
    assert_in_delta 3.67, overall[:mean], 0.01

    group_stats = statement.statistics(participant_ids: group_a.delphi_participants.pluck(:id))
    assert_in_delta 5.0, group_stats[:mean], 0.01
    assert_in_delta 100.0, group_stats[:percent_agreement], 0.01
  end

  test "statistics, response_rate and editable? ignore the pretest participant's responses" do
    round = build_round
    statement = round.delphi_statements.create!(body: "Proposição em pré-teste")
    pretest_participant = round.delphi_study.delphi_participants.create!(
      name: "Pré-teste", email: "pre-teste@example.com", test: true
    )
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: pretest_participant, score: 5)

    assert statement.editable?
    assert_equal 0, statement.response_rate
    assert_nil statement.statistics[:median]

    statement.compute_statistics!
    assert_nil statement.reload.mean_score
  end
end
