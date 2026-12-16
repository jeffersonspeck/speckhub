require "test_helper"

class CertificateTest < ActiveSupport::TestCase
  test "unfinished event cannot receive certificate configuration" do
    certificate = Certificate.new(event: events(:one), certificate_template: certificate_templates(:one))

    assert_not certificate.valid?
    assert certificate.errors[:event].any?
  end

  test "template must belong to event company" do
    event = events(:one)
    event.update_column(:finished, true)
    certificate = Certificate.new(event: event, certificate_template: certificate_templates(:two))

    assert_not certificate.valid?
    assert certificate.errors[:certificate_template].any?
  end

  test "signed validation token resolves certificate and participant" do
    certificate = certificates(:one)
    participant = event_participants(:two)

    resolved_certificate, resolved_participant = Certificate.find_validation(certificate.validation_token_for(participant))

    assert_equal certificate, resolved_certificate
    assert_equal participant, resolved_participant
  end
end
