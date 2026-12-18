require "test_helper"
require_relative "../support/lattes_sample_data"

class LattesImportsControllerTest < ActionDispatch::IntegrationTest
  include LattesSampleData

  setup do
    @user = users(:one)
    sign_in @user
  end

  def with_fake_lattes
    response = Lattes::Client::Response.new(lattes_id: "5616674695113828", data: lattes_sample_data, failed_sections: ["eventos"])
    fake = Object.new
    fake.define_singleton_method(:fetch) { response }
    Lattes::Client.define_singleton_method(:new) { |*| fake }
    yield
  ensure
    Lattes::Client.singleton_class.send(:remove_method, :new)
  end

  test "shows the entry form" do
    get lattes_imports_path
    assert_response :success
    assert_select "input[name=lattes]"
  end

  test "rejects input without a lattes id" do
    post lattes_imports_path, params: { lattes: "meu lattes" }
    assert_redirected_to lattes_imports_path
    assert_equal I18n.t("lattes_import.errors.invalid_id"), flash[:alert]
  end

  test "reads the CV, shows the curation and imports what was chosen" do
    with_fake_lattes do
      assert_difference -> { @user.lattes_imports.count } => 1 do
        post lattes_imports_path, params: { lattes: "https://busca-cv-lattes.cnpq.br/curriculo/5616674695113828" }
      end
    end
    lattes_import = @user.lattes_imports.last
    assert_redirected_to lattes_import_path(lattes_import)
    follow_redirect!
    assert_response :success
    assert_select "select[name^='entries['][name$='[destination]']", count: lattes_import.entries.size
    assert_select "option[selected][value=private_record]", count: lattes_import.entries.size
    assert_select "select[name$='[destination]'] option[selected][value='curriculum:award']", count: 1
    assert_select "select[name$='[destination]'] option[value=skip]", count: lattes_import.entries.size

    keep = lattes_import.entries.find { |entry| entry["section"] == "awards" }["key"]
    decisions = lattes_import.entries.to_h { |entry| [entry["key"], { destination: "skip", visibility: "private_record" }] }
    decisions[keep] = { destination: "curriculum:award", visibility: "public_record" }

    assert_difference -> { @user.curriculum_items.count } => 1, -> { @user.research_projects.count } => 0 do
      patch lattes_import_path(lattes_import), params: { entries: decisions, apply: "1" }
    end
    assert_redirected_to lattes_import_path(lattes_import)
    assert @user.curriculum_items.find_by!(title: "Menção honrosa").visibility_public_record?
  end

  test "cannot open another person's import" do
    other = users(:one).class.where.not(id: @user.id).first
    skip "needs a second user fixture" unless other
    lattes_import = other.lattes_imports.create!(lattes_id: "5616674695113828")
    get lattes_import_path(lattes_import)
    assert_response :not_found
  end
end
