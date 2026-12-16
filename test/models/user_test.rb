require "test_helper"

class UserTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  # test "the truth" do
  #   assert true
  # end
  test "global viewer can access every company" do
    viewer = users(:global_viewer)

    assert viewer.global_read_access?
    assert_equal Company.order(:id).pluck(:id), viewer.accessible_companies.order(:id).pluck(:id)
  end

  test "confirming an account links pending research contributors by matching email" do
    ActiveJob::Base.queue_adapter = :test
    project = users(:one).research_projects.create!(title: "Projeto com convite por e-mail pendente")
    contributor = project.research_contributors.create!(name: "Futura Usuária", email: "futura@example.com")

    new_user = User.new(
      name: "Futura Usuária", email: "FUTURA@example.com", password: "password123", password_confirmation: "password123",
      address: "Rua Nova", phone: "11999990099", city: "São Paulo", city_code: "3550308", zip_code: "01001000",
      province: "SP", country: "Brasil", document: "33333333333", document_type: "cpf"
    )
    new_user.skip_confirmation_notification!
    new_user.save!

    assert_difference("ActionMailer::Base.deliveries.size", 1) do
      perform_enqueued_jobs { new_user.confirm }
    end

    contributor.reload
    assert_equal new_user.id, contributor.user_id
    assert_predicate contributor, :pending?
  end

  test "confirming an account links pending Delphi participants by matching email" do
    ActiveJob::Base.queue_adapter = :test
    project = users(:one).research_projects.create!(title: "Projeto com convite Delphi pendente")
    study = project.delphi_studies.create!(title: "Estudo com convidado sem cadastro")
    participant = study.delphi_participants.create!(name: "Futura Especialista", email: "futura.delphi@example.com")

    new_user = User.new(
      name: "Futura Especialista", email: "FUTURA.DELPHI@example.com", password: "password123", password_confirmation: "password123",
      address: "Rua Nova", phone: "11999990099", city: "São Paulo", city_code: "3550308", zip_code: "01001000",
      province: "SP", country: "Brasil", document: "44444444444", document_type: "cpf"
    )
    new_user.skip_confirmation_notification!
    new_user.save!

    perform_enqueued_jobs { new_user.confirm }

    participant.reload
    assert_equal new_user.id, participant.user_id
    assert participant.registered?
  end

  test "reset_password does not require current_password" do
    user = users(:one)

    assert user.reset_password("newpassword123", "newpassword123")
    assert_empty user.errors[:current_password]
  end

  test "updating password outside of reset still requires current_password" do
    user = users(:one)
    user.password = "newpassword123"
    user.password_confirmation = "newpassword123"

    assert_not user.valid?(:update)
    assert user.errors.of_kind?(:current_password, :blank)
  end

  test "anonymized_email masks the local part and domain while keeping the tld" do
    assert_equal "jo********@gm***.com", User.anonymize_email("joao.silva@gmail.com")
  end

  test "anonymized_email fully masks very short local parts and domains" do
    assert_equal "**@*.io", User.anonymize_email("ab@x.io")
  end

  test "anonymized_email never reveals the full address for a registered user" do
    user = users(:one)

    refute_equal user.email, user.anonymized_email
    assert_includes user.anonymized_email, "@"
  end
end
