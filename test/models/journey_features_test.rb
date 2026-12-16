require "test_helper"

class JourneyFeaturesTest < ActiveSupport::TestCase
  test "profile generates a unique public slug" do
    first = users(:member).create_journey_profile!(headline: "Pesquisadora")
    second = users(:two).create_journey_profile!(headline: "Pesquisador")

    assert first.slug.present?
    assert second.slug.present?
    assert_not_equal first.slug, second.slug
  end

  test "research can reference any active institution, even without a membership" do
    research = users(:member).research_projects.new(title: "Artigo", research_institutions_attributes: [{ company_id: companies(:two).id, position: 0 }])

    assert_predicate research, :valid?
  end

  test "curriculum item can be generated from an approved system participant" do
    participant = event_participants(:two)
    item = CurriculumItem.from_participant(participant, user: users(:two))

    assert item.valid?
    assert item.system_certificate?
    assert_equal participant.event, item.event
    assert_equal participant.event.company, item.company
  end

  test "a user cannot follow themselves" do
    follow = Follow.new(follower: users(:member), followable: users(:member))

    assert_not follow.valid?
  end
end
