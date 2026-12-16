require "test_helper"

class RadarItemsControllerTest < ActionDispatch::IntegrationTest
  PIXEL = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")

  setup do
    @user = users(:member)
    @other = users(:two)
    @research = @user.research_projects.create!(title: "Pesquisa própria")
    @second = @user.research_projects.create!(title: "Segunda pesquisa")
    @foreign = @other.research_projects.create!(title: "Pesquisa alheia", visibility: :public_record)
    sign_in @user
  end

  def image = Rack::Test::UploadedFile.new(StringIO.new(PIXEL), "image/png", true, original_filename: "capa.png")
  def document(name) = Rack::Test::UploadedFile.new(StringIO.new("template"), "text/plain", original_filename: name)

  test "creates an item linked to several own research projects only" do
    post radar_items_url, params: { radar_item: {
      kind: "journal", name: "Revista X", impact: "Qualis A1", submission_on: Date.current + 10,
      image: image, templates: ["", document("modelo.txt")],
      research_project_ids: [@research.id, @second.id, @foreign.id]
    } }

    item = @user.radar_items.sole
    assert_redirected_to radar_item_url(item)
    assert_equal [@research, @second].to_set, item.research_projects.to_set
    assert item.image.attached?
    assert_equal 1, item.templates.count

    get radar_items_url
    assert_select ".radar-blip img"
    get radar_item_url(item)
    assert_response :success
    assert_select "a", text: /modelo.txt/
  end

  test "item without research or dates is listed outside the radar" do
    post radar_items_url, params: { radar_item: { kind: "event", name: "Evento livre" } }

    get radar_items_url(research_project_id: "none")
    assert_response :success
    assert_select ".radar-blip", 0
    assert_select ".radar-row a", text: "Evento livre"
  end

  test "editing keeps existing templates and updates links" do
    item = @user.radar_items.create!(name: "Evento", research_projects: [@research])
    item.templates.attach(io: StringIO.new("a"), filename: "a.txt")

    get edit_radar_item_url(item)
    assert_response :success
    patch radar_item_url(item), params: { radar_item: { name: "Evento 2", templates: ["", document("b.txt")], research_project_ids: [@second.id] } }
    item = RadarItem.find(item.id)
    assert_equal %w[a.txt b.txt], item.templates.map { |file| file.filename.to_s }.sort
    assert_equal [@second], item.research_projects.to_a

    patch radar_item_url(item), params: { radar_item: { name: "Evento 2", templates: [""], remove_templates: [item.templates.first.id] } }
    item = RadarItem.find(item.id)
    assert_equal 1, item.templates.count
    assert_empty item.research_projects
  end

  test "invalid submission with an image renders the form again" do
    post radar_items_url, params: { from_research_project_id: @research.id, radar_item: { name: "", image: image, research_project_ids: [@research.id] } }

    assert_response :unprocessable_entity
    assert_select "input[name='from_research_project_id'][value='#{@research.id}']"
    assert_select "input[name='radar_item[research_project_ids][]'][value='#{@research.id}']", 1
  end

  test "adding from a research project returns to its radar" do
    get new_radar_item_url(from_research_project_id: @research.id)
    assert_select ".picked-list input[name='radar_item[research_project_ids][]'][value='#{@research.id}']"

    post radar_items_url, params: { from_research_project_id: @research.id, radar_item: { name: "Evento", submission_on: Date.current + 3, research_project_ids: [@research.id] } }
    assert_redirected_to research_project_url(@research, anchor: "radar")
    follow_redirect!
    assert_select "#radar .radar-blip.is-urgent", 1
  end

  test "links several radar items from inside the research and unlinks them" do
    items = %w[A B].map { |name| @user.radar_items.create!(name: name) }
    foreign_item = @other.radar_items.create!(name: "Alheio")

    get research_project_url(@research)
    assert_select "#radar-link-form input[type=checkbox]", 2
    post research_project_radar_links_url(@research), params: { radar_item_ids: items.map(&:id) + [foreign_item.id] }
    assert_equal items.to_set, @research.radar_items.reload.to_set

    delete research_project_radar_link_url(@research, items.first)
    assert_equal [items.last], @research.radar_items.reload.to_a
    assert RadarItem.exists?(items.first.id)
  end

  test "collaborators see linked items read-only and outsiders see nothing" do
    item = @user.radar_items.create!(name: "Evento compartilhado", research_projects: [@research, @second])
    @research.update!(visibility: :public_record)
    sign_out @user
    sign_in @other

    get research_project_url(@research)
    assert_response :success
    assert_select "#radar", 0
    get radar_item_url(item)
    assert_response :not_found
    post research_project_radar_links_url(@research), params: { radar_item_ids: [] }
    assert_response :not_found

    @research.research_contributors.create!(user: @other, name: @other.name, email: @other.email).update_column(:status, ResearchContributor.statuses[:accepted])
    get research_project_url(@research)
    assert_select "#radar .radar-row", 1
    assert_select "#radar .radar-row form", 0
    get radar_item_url(item)
    assert_response :success
    assert_select "a[href='#{edit_radar_item_path(item)}']", 0
    assert_select "a", text: @second.title, count: 0
    get edit_radar_item_url(item)
    assert_response :not_found
    delete research_project_radar_link_url(@research, item)
    assert_response :not_found
  end

  test "deleting research keeps the item and deleting the item keeps the research" do
    item = @user.radar_items.create!(name: "Evento", research_projects: [@research, @second])
    @research.destroy!
    assert_equal [@second], item.reload.research_projects.to_a

    delete radar_item_url(item)
    assert_redirected_to radar_items_url
    assert ResearchProject.exists?(@second.id)
  end

  test "the camera-ready date has its own point, icon and line on the card" do
    item = @user.radar_items.create!(name: "Simpósio", camera_ready_on: Date.current + 10)

    get radar_items_url
    assert_select ".radar-blip.radar-date-camera_ready i.fa-file-circle-check", 1
    assert_select ".radar-legend .radar-date-camera_ready i.fa-file-circle-check", 1
    card = Nokogiri::HTML5.fragment(css_select("template[data-item='#{item.id}']").sole.inner_html)
    line = card.css("li[data-date='camera_ready']").sole
    assert line.at_css("i.fa-file-circle-check")
    assert_includes line.text, "Versão final (camera-ready)"
  end

  test "shows when an event takes place, next to its next date" do
    start = Date.current + 60
    item = @user.radar_items.create!(name: "Congresso", submission_on: Date.current + 5, starts_on: start, ends_on: start + 2)
    period = "de #{I18n.l(start)} a #{I18n.l(start + 2)}"

    get radar_items_url
    assert_select ".radar-row small", text: "Submissão até #{I18n.l(item.submission_on)}"
    assert_select ".radar-row small", text: "Evento #{period}"
    assert_select ".radar-blip", 2
    assert_select ".radar-blip.radar-date-submission[aria-label*='Submissão até']", 1
    assert_select ".radar-blip.radar-date-event[aria-label*='#{period}']", 1
    assert_select ".radar-legend .radar-key", 6
    card = Nokogiri::HTML5.fragment(css_select("template[data-item='#{item.id}']").sole.inner_html)
    assert_equal %w[submission event], card.css("li").map { |row| row["data-date"] }
    assert_includes card.text, period.upcase_first
    get radar_item_url(item)
    assert_select "dt", text: "Data do evento"
    assert_select "dd", text: period.upcase_first

    item.update!(submission_on: nil, ends_on: nil)
    get radar_items_url
    assert_select ".radar-row small", text: "Evento em #{I18n.l(start)}", count: 1
    assert_select ".radar-row small", 2

    get new_radar_item_url
    assert_select "label[for='radar_item_ends_on']", text: "Fim do evento"
  end

  test "a journal has a publication date and no end" do
    item = @user.radar_items.create!(name: "Revista", kind: :journal, starts_on: Date.current + 10, ends_on: Date.current + 12)
    assert_nil item.ends_on

    get radar_item_url(item)
    assert_response :success
    assert_select "dt", text: "Publicação da edição"
    assert_select "dt", text: "Data do evento", count: 0
  end

  test "a call is added inside its event and shown with it" do
    start = Date.current + 60
    main = @user.radar_items.create!(name: "CSBC", starts_on: start, ends_on: start + 4)
    get radar_item_url(main)
    assert_select "#calls a[href='#{new_radar_item_path(parent_id: main.id)}']"

    get new_radar_item_url(parent_id: main.id)
    assert_response :success
    assert_select "input[name='radar_item[parent_id]'][value='#{main.id}']"
    assert_select "#institution-radar", 0

    post radar_items_url, params: { radar_item: { parent_id: main.id, kind: "event", name: "WEI", submission_on: Date.current + 5 } }
    assert_redirected_to radar_item_url(main)
    call = main.calls.sole
    get radar_item_url(main)
    assert_select "#calls .radar-row a", text: "CSBC › WEI"
    get radar_item_url(call)
    assert_select ".page-heading a[href='#{radar_item_path(main)}']", text: "CSBC"
    assert_select "dd", text: "De #{I18n.l(start)} a #{I18n.l(start + 4)}"

    get edit_radar_item_url(main)
    assert_select "input[name='radar_item[parent_id]']", 0
  end

  test "does not reveal someone else's item through the parent field" do
    other = users(:two).radar_items.create!(name: "Segredo")
    post radar_items_url, params: { radar_item: { parent_id: other.id, kind: "event", name: "" } }
    assert_response :unprocessable_entity
    assert_select "h1", text: /Segredo/, count: 0
    post radar_items_url, params: { radar_item: { parent_id: other.id, kind: "event", name: "Minha" } }
    assert_nil @user.radar_items.find_by!(name: "Minha").parent_id
    assert_empty other.calls
  end

  test "the autocompletes offer own events and unpublished research" do
    csbc = @user.radar_items.create!(name: "Congresso da Sociedade", acronym: "CSBC", year: 2027)
    @user.radar_items.create!(name: "CTD", acronym: "CSBC", parent: csbc)
    users(:two).radar_items.create!(name: "CSBC alheio")
    names = ->(**params) { get(autocomplete_url(**params)); JSON.parse(response.body).fetch("results").map { |result| result["text"] } }

    assert_equal ["Congresso da Sociedade"], names.(resource: "radar_events", q: "csbc")
    assert_empty names.(resource: "radar_events", q: "csbc", except: csbc.id)

    @second.update!(status: :published)
    assert_includes names.(resource: "research_projects", context: "radar"), @research.title
    refute_includes names.(resource: "research_projects", context: "radar"), @second.title
    assert_includes names.(resource: "research_projects", context: "radar_filter"), "Sem pesquisa vinculada"
  end

  test "editing keeps a link to research that was published since" do
    item = @user.radar_items.create!(name: "Evento", research_projects: [@research])
    @research.update!(status: :published)
    get edit_radar_item_url(item)
    assert_select ".picked-list input[value='#{@research.id}']", 1
  end

  test "the filter stays hidden until it is in use" do
    get radar_items_url
    assert_select "#radar-filters.collapse:not(.show) form"
    get radar_items_url(kind: "event")
    assert_select "#radar-filters.collapse.show form"
  end

  test "narrows the radar to one's own research, to the research one joined, or to both" do
    @foreign.research_contributors.create!(user: @user).accept!
    @user.radar_items.create!(name: "Sem pesquisa")
    @user.radar_items.create!(name: "Da minha", research_projects: [@research])
    @other.radar_items.create!(name: "Da outra", research_projects: [@foreign])
    @other.radar_items.create!(name: "Invisível", research_projects: [@other.research_projects.create!(title: "Fechada")])

    { nil => ["Da minha", "Sem pesquisa"], "mine" => ["Da minha"], "participating" => ["Da outra"], "both" => ["Da minha", "Da outra"] }.each do |scope, names|
      get radar_items_url(research_scope: scope)
      assert_equal names, css_select(".radar-row a").map { |link| link.text.strip }.sort, scope.inspect
    end
    assert_select "#radar-filters.show select[name=research_scope] option[selected]", text: "Ambas"
  end
end
