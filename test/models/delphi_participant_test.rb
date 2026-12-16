require "test_helper"

class DelphiParticipantTest < ActiveSupport::TestCase
  def build_study
    user = users(:one)
    research_project = user.research_projects.create!(title: "Projeto Delphi")
    research_project.delphi_studies.create!(title: "Estudo")
  end

  test "qualifications are required once the terms are accepted" do
    study = build_study
    participant = study.delphi_participants.new(name: "Especialista", email: "especialista@example.com", terms_accepted_at: Time.current)

    assert_not participant.valid?
    assert_includes participant.errors[:qualifications], "não pode ficar em branco"
  end

  test "rejects a participant group that belongs to a different study" do
    study = build_study
    other_group = build_study.delphi_participant_groups.create!(name: "Grupo de outro estudo")
    participant = study.delphi_participants.new(name: "Especialista", email: "especialista@example.com", delphi_participant_group: other_group)

    assert_not participant.valid?
    assert_includes participant.errors[:delphi_participant_group], "não é válido"
  end

  test "terms_accepted? reflects whether terms_accepted_at is set" do
    study = build_study
    participant = study.delphi_participants.create!(name: "Especialista", email: "especialista@example.com")

    assert_not participant.terms_accepted?

    participant.update!(qualifications: "Doutor em Educação", terms_accepted_at: Time.current)

    assert participant.terms_accepted?
  end

  test "pretest_expired? is true only for test participants whose link is older than 1 hour" do
    study = build_study
    real_participant = study.delphi_participants.create!(name: "Especialista", email: "especialista@example.com", invited_at: 2.hours.ago)
    fresh_test_participant = study.delphi_participants.create!(name: "Pré-teste", email: "pre-teste@example.com", test: true)
    stale_test_participant = study.delphi_participants.create!(name: "Pré-teste antigo", email: "pre-teste-antigo@example.com", test: true, invited_at: 2.hours.ago)

    assert_not real_participant.pretest_expired?
    assert_not fresh_test_participant.pretest_expired?
    assert stale_test_participant.pretest_expired?
  end

  test "refresh_pretest_access! issues a new token and resets the link's age, but only for test participants" do
    study = build_study
    test_participant = study.delphi_participants.create!(name: "Pré-teste", email: "pre-teste@example.com", test: true, invited_at: 2.hours.ago)
    old_token = test_participant.token

    test_participant.refresh_pretest_access!

    assert_not_equal old_token, test_participant.token
    assert_not test_participant.pretest_expired?

    real_participant = study.delphi_participants.create!(name: "Especialista", email: "especialista@example.com")
    old_real_token = real_participant.token

    real_participant.refresh_pretest_access!

    assert_equal old_real_token, real_participant.token
  end

  test "track_round_access! counts repeated visits to the same round and resets when the round changes" do
    study = build_study
    participant = study.delphi_participants.create!(name: "Especialista", email: "especialista@example.com")
    first_round = study.delphi_rounds.create!
    second_round = study.delphi_rounds.create!

    participant.track_round_access!(first_round)
    participant.track_round_access!(first_round)
    participant.track_round_access!(first_round)

    assert_equal 3, participant.round_access_count_for(first_round)
    assert_equal 0, participant.round_access_count_for(second_round)

    participant.track_round_access!(second_round)

    assert_equal 1, participant.round_access_count_for(second_round)
    assert_equal 0, participant.round_access_count_for(first_round)
  end
end
