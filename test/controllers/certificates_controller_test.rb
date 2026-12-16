require "test_helper"

class CertificatesControllerTest < ActionDispatch::IntegrationTest
  test "manager configures certificate only with a template from event company" do
    sign_in users(:one)
    event = events(:one)
    event.update_column(:finished, true)

    assert_difference("Certificate.count") do
      post event_certificates_url(event), params: {
        certificate: {
          certificate_template_id: certificate_templates(:one).id,
          name: "Certificado de Participação"
        }
      }
    end

    certificate = Certificate.order(:created_at).last
    assert_equal event.company_id, certificate.certificate_template.company_id
    assert_redirected_to event_certificate_url(event, certificate)
  end

  test "template from another company is rejected" do
    sign_in users(:one)
    event = events(:one)
    event.update_column(:finished, true)

    assert_no_difference("Certificate.count") do
      post event_certificates_url(event), params: {
        certificate: {
          certificate_template_id: certificate_templates(:two).id,
          name: "Certificado inválido"
        }
      }
    end

    assert_response :unprocessable_entity
  end

  test "certificate validation accepts signed token" do
    certificate = certificates(:one)
    participant = event_participants(:two)
    token = certificate.validation_token_for(participant)

    get validate_certificate_url(token: token)

    assert_response :success
    assert_includes response.body, "Certificado válido"
  end

  test "certificate validation rejects invalid token" do
    get validate_certificate_url(token: "invalid-token")

    assert_response :not_found
    assert_includes response.body, "Certificado inválido"
  end
  test "manual lookup redirects when signed key and participant document match" do
    certificate = certificates(:one)
    participant = event_participants(:two)
    token = certificate.validation_token_for(participant)

    post lookup_certificate_url, params: {
      certificate_key: token,
      document_number: "222.222.222-22"
    }

    assert_redirected_to validate_certificate_url(token: token)
    follow_redirect!
    assert_response :success
    assert_includes response.body, participant.name
  end

  test "manual lookup does not disclose certificate for a different document" do
    certificate = certificates(:one)
    participant = event_participants(:two)

    post lookup_certificate_url, params: {
      certificate_key: certificate.validation_token_for(participant),
      document_number: "11111111111"
    }

    assert_response :not_found
    assert_includes response.body, I18n.t("app.certificates.lookup_invalid")
    assert_not_includes response.body, participant.name
  end

  test "selected company can render certificate index" do
    sign_in users(:two)
    post select_company_url, params: { company_id: companies(:two).id }

    get certificates_url

    assert_response :success
    assert_includes response.body, certificates(:one).event.name
  end
end
