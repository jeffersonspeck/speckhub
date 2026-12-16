require "test_helper"

class DelphiRoundTest < ActiveSupport::TestCase
  def build_study
    user = users(:one)
    research_project = user.research_projects.create!(title: "Projeto Delphi")
    research_project.delphi_studies.create!(title: "Estudo", scale_min: 1, scale_max: 5)
  end

  test "rejects an estimated end date earlier than the estimated start date" do
    study = build_study
    round = study.delphi_rounds.new(estimated_start_date: Date.new(2026, 3, 1), estimated_end_date: Date.new(2026, 2, 1))

    assert_not round.valid?
    assert_includes round.errors[:estimated_end_date], I18n.t("activerecord.errors.models.delphi_round.attributes.estimated_end_date.before_start")
  end

  test "participant_statuses reports completed, partial and pending participants" do
    study = build_study
    complete_participant = study.delphi_participants.create!(name: "Completou", email: "completou@example.com")
    partial_participant = study.delphi_participants.create!(name: "Parcial", email: "parcial@example.com")
    pending_participant = study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")
    round = study.delphi_rounds.create!
    first_statement = round.delphi_statements.create!(body: "Primeira proposição")
    second_statement = round.delphi_statements.create!(body: "Segunda proposição")
    round.open!

    DelphiResponse.create!(delphi_statement: first_statement, delphi_participant: complete_participant, score: 3)
    DelphiResponse.create!(delphi_statement: second_statement, delphi_participant: complete_participant, score: 4)
    complete_participant.update!(last_finalized_round_id: round.id)
    DelphiResponse.create!(delphi_statement: first_statement, delphi_participant: partial_participant, score: 2)

    statuses = round.participant_statuses.index_by { |status| status.participant }

    assert statuses[complete_participant].completed?
    assert_equal 2, statuses[complete_participant].responded_count

    assert_not statuses[partial_participant].completed?
    assert_equal 1, statuses[partial_participant].responded_count

    assert_not statuses[pending_participant].completed?
    assert_equal 0, statuses[pending_participant].responded_count
  end

  test "participant_statuses reports how many times each participant accessed this round" do
    study = build_study
    participant = study.delphi_participants.create!(name: "Visitante", email: "visitante@example.com")
    round = study.delphi_rounds.create!
    round.delphi_statements.create!(body: "Proposição")
    round.open!

    participant.track_round_access!(round)
    participant.track_round_access!(round)

    status = round.participant_statuses.find { |s| s.participant == participant }

    assert_equal 2, status.access_count
  end

  test "participant_statuses does not mark someone as completed just because they answered every statement without finalizing" do
    study = build_study
    participant = study.delphi_participants.create!(name: "Respondeu mas não finalizou", email: "respondeu@example.com")
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição")
    round.open!

    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 3)

    status = round.participant_statuses.find { |s| s.participant == participant }

    assert_equal 1, status.responded_count
    assert_equal 1, status.total
    assert_not status.completed?
  end

  test "participant_statuses excludes test participants and removed/declined ones" do
    study = build_study
    real_participant = study.delphi_participants.create!(name: "Real", email: "real@example.com")
    study.delphi_participants.create!(name: "Pré-teste", email: "pre-teste@example.com", test: true)
    removed_participant = study.delphi_participants.create!(name: "Removido", email: "removido@example.com")
    removed_participant.update!(status: :removed)
    round = study.delphi_rounds.create!

    participants = round.participant_statuses.map(&:participant)

    assert_includes participants, real_participant
    assert_equal 1, participants.size
  end
end
