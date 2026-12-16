require "test_helper"

class ContentReportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @discussion = Discussion.create!(user: users(:member), title: "Conteúdo denunciável", body: "Texto preservado", anonymous: true)
  end

  test "user reports content with reason link and snapshot" do
    sign_in users(:two)

    assert_difference("ContentReport.count") do
      post content_reports_url, params: {
        reportable_type: "Discussion",
        reportable_id: @discussion.id,
        reported_url: discussion_url(@discussion),
        content_report: { reason: "harassment", details: "Motivo detalhado" }
      }
    end

    report = ContentReport.order(:created_at).last
    assert_equal users(:two), report.reporter
    assert_equal @discussion, report.reportable
    assert_equal discussion_url(@discussion), report.reported_url
    assert_includes report.content_snapshot, "Texto preservado"
  end

  test "admin sees reporter and anonymous author and reviews report" do
    report = ContentReport.create!(reporter: users(:two), reportable: @discussion, reason: "spam")
    sign_in users(:admin)

    get content_reports_url
    assert_includes response.body, users(:two).name

    get content_report_url(report)
    assert_includes response.body, users(:member).name

    patch content_report_url(report), params: {
      content_report: { status: "actioned", resolution_notes: "Conteúdo analisado" }
    }
    assert_predicate report.reload, :actioned?
    assert_equal users(:admin), report.reviewed_by
  end

  test "master can inspect reports but regular user cannot" do
    report = ContentReport.create!(reporter: users(:two), reportable: @discussion, reason: "spam")
    sign_in users(:master)
    get content_report_url(report)
    assert_response :success
    assert_includes response.body, users(:member).name

    sign_out users(:master)
    sign_in users(:member)
    get content_reports_url
    assert_redirected_to painel_url
  end


  test "user cannot report another user private research" do
    private_research = ResearchProject.create!(
      user: users(:member),
      title: "Pesquisa reservada",
      visibility: :private_record
    )
    sign_in users(:two)

    assert_no_difference("ContentReport.count") do
      post content_reports_url, params: {
        reportable_type: "ResearchProject",
        reportable_id: private_research.id,
        content_report: { reason: "other" }
      }
    end
    assert_redirected_to painel_url
  end

  test "unsafe reported url is discarded" do
    sign_in users(:two)

    assert_difference("ContentReport.count") do
      post content_reports_url, params: {
        reportable_type: "Discussion",
        reportable_id: @discussion.id,
        reported_url: "javascript:alert(1)",
        content_report: { reason: "spam" }
      }
    end

    assert_nil ContentReport.order(:created_at).last.reported_url
    assert_redirected_to painel_url
  end
  test "unsupported reportable type is rejected" do
    sign_in users(:two)

    assert_no_difference("ContentReport.count") do
      post content_reports_url, params: {
        reportable_type: "Certificate",
        reportable_id: certificates(:one).id,
        content_report: { reason: "other" }
      }
    end
    assert_response :not_found
  end
end
