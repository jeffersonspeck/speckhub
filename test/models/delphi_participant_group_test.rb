require "test_helper"

class DelphiParticipantGroupTest < ActiveSupport::TestCase
  def build_study
    user = users(:one)
    research_project = user.research_projects.create!(title: "Projeto Delphi")
    research_project.delphi_studies.create!(title: "Estudo", scale_min: 1, scale_max: 5)
  end

  test "requires a name, unique within the study regardless of case" do
    study = build_study
    study.delphi_participant_groups.create!(name: "Enfermeiros")

    duplicate = study.delphi_participant_groups.new(name: "enfermeiros")
    assert_not duplicate.valid?

    blank = study.delphi_participant_groups.new(name: "")
    assert_not blank.valid?
  end

  test "the same group name is allowed in a different study" do
    study = build_study
    other_study = build_study
    study.delphi_participant_groups.create!(name: "Enfermeiros")

    assert other_study.delphi_participant_groups.new(name: "Enfermeiros").valid?
  end

  test "destroying a group leaves its participants without a group instead of removing them" do
    study = build_study
    group = study.delphi_participant_groups.create!(name: "Médicos")
    participant = study.delphi_participants.create!(name: "Ana", email: "ana@example.com", delphi_participant_group: group)

    group.destroy!

    assert_nil participant.reload.delphi_participant_group_id
  end
end
