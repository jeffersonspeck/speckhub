require "test_helper"

class DelphiStudyTest < ActiveSupport::TestCase
  def build_study(attributes = {})
    user = users(:one)
    research_project = user.research_projects.create!(title: "Projeto Delphi")
    research_project.delphi_studies.new({ title: "Estudo de especialistas" }.merge(attributes))
  end

  test "applies default scale, threshold and owner from the research project" do
    study = build_study
    study.save!

    assert_equal study.research_project.user, study.user
    assert_equal 70, study.consensus_threshold
    assert_equal 1, study.scale_min
    assert_equal 5, study.scale_max
    assert study.draft?
    assert study.classic?
  end

  test "requires scale_max greater than scale_min" do
    study = build_study(scale_min: 5, scale_max: 5)

    assert_not study.valid?
    assert_includes study.errors[:scale_max], I18n.t("activerecord.errors.models.delphi_study.attributes.scale_max.greater_than_min")
  end

  test "rejects an estimated end date earlier than the estimated start date" do
    study = build_study(estimated_start_date: Date.new(2026, 3, 1), estimated_end_date: Date.new(2026, 2, 1))

    assert_not study.valid?
    assert_includes study.errors[:estimated_end_date], I18n.t("activerecord.errors.models.delphi_study.attributes.estimated_end_date.before_start")
  end

  test "accepts an estimated end date on or after the estimated start date" do
    study = build_study(estimated_start_date: Date.new(2026, 3, 1), estimated_end_date: Date.new(2026, 3, 1))

    assert study.valid?
  end

  test "max_rounds_reached? once the round count hits the configured limit" do
    study = build_study(max_rounds: 1)
    study.save!

    assert_not study.max_rounds_reached?

    study.delphi_rounds.create!

    assert study.max_rounds_reached?
  end

  test "current_round prefers the open round over the latest one" do
    study = build_study
    study.save!
    first_round = study.delphi_rounds.create!
    first_round.close!
    second_round = study.delphi_rounds.create!
    second_round.open!

    assert_equal second_round, study.current_round
  end

  test "closed_for_participants? is true once the study is completed or archived" do
    study = build_study
    study.save!

    assert_not study.closed_for_participants?

    study.update!(status: :completed)
    assert study.closed_for_participants?

    study.update!(status: :archived)
    assert study.closed_for_participants?

    study.update!(status: :in_progress)
    assert_not study.closed_for_participants?
  end

  test "closed_for_participants? is true once the last allowed round is closed" do
    study = build_study(max_rounds: 2)
    study.save!
    first = study.delphi_rounds.create!
    first.open!
    first.close!
    assert_not study.closed_for_participants?, "a second round can still be opened"

    second = study.delphi_rounds.create!
    assert_not study.closed_for_participants?, "the last round has not been answered yet"
    second.open!
    assert_not study.closed_for_participants?
    second.close!
    assert study.reload.closed_for_participants?
  end

  test "closing a round of a study with no round limit keeps the links working" do
    study = build_study
    study.save!
    round = study.delphi_rounds.create!
    round.open!
    round.close!
    assert_not study.reload.closed_for_participants?
  end

  test "scale_legend_for returns the configured legend for a value, blank otherwise" do
    study = build_study(scale_legends: { "1" => "Discordo totalmente", "5" => "Concordo totalmente" })
    study.save!

    assert_equal "Discordo totalmente", study.scale_legend_for(1)
    assert_equal "Concordo totalmente", study.scale_legend_for(5)
    assert_nil study.scale_legend_for(3)
  end

  test "scale_legends outside the current scale_min..scale_max range are dropped on save" do
    study = build_study(scale_min: 1, scale_max: 3, scale_legends: { "1" => "Discordo", "2" => "Neutro", "3" => "Concordo", "7" => "Fora da escala" })
    study.save!

    assert_equal({ "1" => "Discordo", "2" => "Neutro", "3" => "Concordo" }, study.reload.scale_legends)
  end

  test "blank scale_legends values are dropped on save" do
    study = build_study(scale_legends: { "1" => "Discordo totalmente", "2" => "" })
    study.save!

    assert_equal({ "1" => "Discordo totalmente" }, study.reload.scale_legends)
  end

  test "anonymized_participant_number assigns a stable number per participant by invitation order" do
    study = build_study
    study.save!
    first = study.delphi_participants.create!(name: "Primeiro", email: "primeiro@example.com")
    second = study.delphi_participants.create!(name: "Segundo", email: "segundo@example.com")
    pretest = study.delphi_participants.create!(name: "Pretest", email: "pretest@example.com", test: true)

    assert_equal 1, study.anonymized_participant_number(first)
    assert_equal 2, study.anonymized_participant_number(second)
    assert_nil study.anonymized_participant_number(pretest)
  end
end
