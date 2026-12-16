require "test_helper"

class RadarImportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    @author = users(:two)
    @user = users(:member)
    @item = @author.radar_items.create!(name: "SBIE", submission_on: Date.current + 20, notes: "segredo", shared_publicly: true,
                                        research_projects: [@author.research_projects.create!(title: "Minha")])
    @item.image.attach(io: StringIO.new(file_fixture_png), filename: "a.png", content_type: "image/png")
    @item.templates.attach(io: StringIO.new("modelo"), filename: "modelo.txt", content_type: "text/plain")
    sign_in @user
  end

  test "a public item is offered below the radar and imported once" do
    hidden = @author.radar_items.create!(name: "Particular", submission_on: Date.current + 20)
    over = @author.radar_items.create!(name: "Passado", submission_on: Date.current - 1, shared_publicly: true)
    get radar_items_url
    assert_select "#public-radar .radar-public-item strong", text: "SBIE"
    assert_select "#public-radar .radar-public-item strong", text: hidden.name, count: 0
    assert_select "#public-radar .radar-public-item strong", text: over.name, count: 0
    get radar_items_url(public_q: "outro")
    assert_select ".radar-public-item", 0

    assert_difference("@user.radar_items.count", 1) { 2.times { post radar_imports_url, params: { radar_item_id: @item.id } } }
    assert_redirected_to radar_items_url
    copy = @user.radar_items.sole
    assert_equal @item.identity_key, copy.identity_key
    assert_equal @item.submission_on, copy.submission_on
    assert_nil copy.notes
    assert_empty copy.research_projects
    refute copy.shared_publicly?
    get radar_items_url
    assert_select ".radar-public-item", 0

    perform_enqueued_jobs { @item.destroy! }
    assert_equal "modelo", copy.reload.templates.sole.download
    assert copy.image.blob.persisted?
  end

  test "items that are not public cannot be imported" do
    @item.update!(shared_publicly: false)
    post radar_imports_url, params: { radar_item_id: @item.id }
    assert_response :not_found
    assert_empty @user.radar_items
  end

  test "a call brings its event along, or joins the one already there" do
    main = @author.radar_items.create!(name: "CSBC", acronym: "CSBC", year: Date.current.year + 1, starts_on: Date.current + 200, submission_on: Date.current + 9)
    ctd = @author.radar_items.create!(name: "CTD", parent: main, submission_on: Date.current + 30, shared_publicly: true)
    wei = @author.radar_items.create!(name: "WEI", parent: main, submission_on: Date.current + 30, shared_publicly: true)

    [ctd, wei].each { |call| post radar_imports_url, params: { radar_item_id: call.id } }
    mine = @user.radar_items.main.sole
    assert_equal main.identity_key, mine.identity_key
    assert_equal main.starts_on, mine.starts_on
    assert_nil mine.submission_on, "the event itself was not shared"
    assert_equal %w[CTD WEI], mine.calls.map(&:name).sort
  end

  test "an item of one's own institution is followed instead of copied" do
    institutional = companies(:one).radar_items.create!(name: "RBIE", kind: :journal, shared_publicly: true)
    post radar_imports_url, params: { radar_item_id: institutional.id }
    assert_equal [institutional], @user.radar_subscriptions.map(&:radar_item)
    assert_empty @user.radar_items
  end

  test "the form decides what is public" do
    post radar_items_url, params: { radar_item: { name: "Aberto", kind: "event", shared_publicly: "1" } }
    assert @user.radar_items.sole.shared_publicly?
    get new_radar_item_url(parent_id: @user.radar_items.sole.id)
    assert_select "input[name='radar_item[shared_publicly]'][checked]"
  end

  private

  def file_fixture_png
    Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
  end
end
