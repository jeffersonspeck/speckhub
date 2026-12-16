require "test_helper"

class CertificateTemplatesControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }
  end

  test "lists only templates from selected company" do
    get certificate_templates_url

    assert_response :success
    assert_includes response.body, certificate_templates(:one).name
    assert_not_includes response.body, certificate_templates(:two).name
  end

  test "renders new template form for selected company" do
    get new_certificate_template_url

    assert_response :success
    assert_not_includes response.body, "certificate_template_company_id"
  end

  test "server assigns template company and creator" do
    assert_difference("CertificateTemplate.count") do
      post certificate_templates_url, params: {
        certificate_template: {
          name: "Modelo Seguro",
          company_id: companies(:two).id,
          created_by: users(:two).id,
          layout_structure: {}
        }
      }
    end

    template = CertificateTemplate.order(:created_at).last
    assert_equal companies(:one), template.company
    assert_equal users(:one), template.creator
  end
end
