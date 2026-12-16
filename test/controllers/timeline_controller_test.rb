require "test_helper"

class TimelineControllerTest < ActionDispatch::IntegrationTest
  setup do
    @viewer = users(:member)
    @followed_user = users(:two)
    @profile = @followed_user.create_journey_profile!(
      slug: "timeline-pessoa-seguida",
      public: true,
      show_research: true,
      show_curriculum: true
    )
    @followed_company = companies(:two)

    @viewer.follows.create!(followable: @followed_user)
    @viewer.follows.create!(followable: @followed_company)
    sign_in @viewer
  end

  test "timeline combines public followed content chronologically with access and report actions" do
    research = @followed_user.research_projects.create!(
      title: "Pesquisa pública da timeline",
      summary: "<p>Resumo da pesquisa</p>",
      visibility: :public_record
    )
    curriculum = @followed_user.curriculum_items.create!(
      title: "Currículo público da timeline",
      description: "<p>Descrição curricular</p>",
      visibility: :public_record
    )
    discussion = @followed_user.discussions.create!(
      title: "Discussão pública da timeline",
      body: "<p>Conteúdo da discussão</p>"
    )
    event = events(:two)

    event.update_columns(created_at: 4.days.ago, updated_at: 4.days.ago)
    research.update_columns(created_at: 3.days.ago, updated_at: 3.days.ago)
    curriculum.update_columns(created_at: 2.days.ago, updated_at: 2.days.ago)
    discussion.update_columns(created_at: 1.day.ago, updated_at: 1.day.ago)

    get timeline_url

    assert_response :success
    entries = css_select(".timeline-entry")
    assert_equal [
      "timeline-discussion-#{discussion.id}",
      "timeline-curriculum-#{curriculum.id}",
      "timeline-research-#{research.id}",
      "timeline-event-#{event.id}"
    ], entries.map { |entry| entry["id"] }

    assert_timeline_entry(
      discussion,
      discussion_path(discussion),
      "Discussion"
    )
    assert_timeline_entry(
      curriculum,
      public_profile_path(@profile.slug),
      "CurriculumItem"
    )
    assert_timeline_entry(
      research,
      public_profile_research_path(@profile.slug, research),
      "ResearchProject"
    )
    assert_timeline_entry(
      event,
      event_details_path(event),
      "Event"
    )

    assert_select ".timeline-entry .timeline-entry-actions .btn-outline-danger", count: 4
  end

  test "timeline excludes non public hidden anonymous and unfollowed content" do
    followers_research = @followed_user.research_projects.create!(
      title: "Pesquisa somente para seguidores",
      visibility: :followers_only
    )
    private_curriculum = @followed_user.curriculum_items.create!(
      title: "Currículo privado",
      visibility: :private_record
    )
    anonymous_discussion = @followed_user.discussions.create!(
      title: "Discussão anônima correlacionável",
      body: "Não deve revelar autoria",
      anonymous: true
    )
    hidden_discussion = @followed_user.discussions.create!(
      title: "Discussão oculta",
      body: "Não deve aparecer",
      status: :hidden
    )

    private_event = events(:two).dup
    private_event.assign_attributes(name: "Evento privado da timeline", public: false, published: true)
    private_event.save!

    unpublished_event = events(:two).dup
    unpublished_event.assign_attributes(name: "Evento não publicado da timeline", public: true, published: false)
    unpublished_event.save!

    unfollowed_user = users(:one)
    unfollowed_user.create_journey_profile!(slug: "timeline-pessoa-nao-seguida", public: true)
    unfollowed_item = unfollowed_user.curriculum_items.create!(
      title: "Currículo público não seguido",
      visibility: :public_record
    )

    get timeline_url

    assert_response :success
    [
      followers_research.title,
      private_curriculum.title,
      anonymous_discussion.title,
      hidden_discussion.title,
      private_event.name,
      unpublished_event.name,
      unfollowed_item.title
    ].each do |hidden_title|
      assert_not_includes response.body, hidden_title
    end
  end

  test "profile publication preferences control research and curriculum entries" do
    research = @followed_user.research_projects.create!(
      title: "Pesquisa pública desabilitada no perfil",
      visibility: :public_record
    )
    curriculum = @followed_user.curriculum_items.create!(
      title: "Currículo público desabilitado no perfil",
      visibility: :public_record
    )
    @profile.update!(show_research: false, show_curriculum: false)

    get timeline_url

    assert_response :success
    assert_not_includes response.body, research.title
    assert_not_includes response.body, curriculum.title
  end

  test "timeline includes updates from the viewer's own research and research they contribute to, regardless of follows" do
    own_project = @viewer.research_projects.create!(title: "Pesquisa própria da timeline")
    own_update = own_project.research_project_updates.create!(user: @viewer, body: "Atualização própria")

    other_owner = users(:one)
    shared_project = other_owner.research_projects.create!(title: "Pesquisa compartilhada da timeline")
    shared_project.research_contributors.create!(user: @viewer).accept!
    shared_update = shared_project.research_project_updates.create!(user: other_owner, body: "Atualização compartilhada")

    unrelated_project = @followed_user.research_projects.create!(title: "Pesquisa alheia", visibility: :private_record)
    unrelated_update = unrelated_project.research_project_updates.create!(user: @followed_user, body: "Nao deveria aparecer")

    get timeline_url

    assert_response :success
    assert_select "#timeline-research_update-#{own_update.id}"
    assert_select "#timeline-research_update-#{shared_update.id}"
    assert_select "#timeline-research_update-#{unrelated_update.id}", count: 0
  end

  test "timeline paginates the complete followed history instead of truncating it" do
    31.times do |index|
      discussion = @followed_user.discussions.create!(
        title: "Discussão histórica #{index.to_s.rjust(2, "0")}",
        body: "Conteúdo histórico"
      )
      discussion.update_columns(created_at: index.days.ago, updated_at: index.days.ago)
    end

    get timeline_url

    assert_response :success
    assert_select ".timeline-entry", count: 25
    assert_select ".pagination"

    get timeline_url(page: 2)

    assert_response :success
    assert_select ".timeline-entry", count: 7
    assert_includes response.body, "Discussão histórica 30"
  end

  private

  def assert_timeline_entry(item, destination, reportable_type)
    entry_id = "timeline-#{timeline_type_for(item)}-#{item.id}"

    assert_select "##{entry_id}" do
      assert_select "a[href='#{destination}']", minimum: 2
      assert_select ".timeline-entry-actions a.btn-outline-danger", count: 1 do |links|
        report_uri = URI.parse(links.first["href"])
        params = Rack::Utils.parse_nested_query(report_uri.query)

        assert_equal new_content_report_path, report_uri.path
        assert_equal reportable_type, params["reportable_type"]
        assert_equal item.id.to_s, params["reportable_id"]
        assert_equal destination, params["reported_url"]
      end
    end
  end

  def timeline_type_for(item)
    {
      "Discussion" => "discussion",
      "CurriculumItem" => "curriculum",
      "ResearchProject" => "research",
      "Event" => "event"
    }.fetch(item.class.base_class.name)
  end
end
