require "test_helper"

class CurriculumItemMembersAndCertificateTest < ActionDispatch::IntegrationTest
  setup do
    @owner = users(:no_company)
    @profile = @owner.create_journey_profile!(slug: "perfil-com-banca", public: true, show_curriculum: true)
  end

  test "the owner adds the student and the board, each with a role and an institution" do
    sign_in @owner

    assert_difference -> { CurriculumItemMember.count }, 3 do
      post curriculum_items_url, params: {
        curriculum_item: {
          title: "Banca de mestrado",
          visibility: "public_record",
          curriculum_item_members_attributes: {
            "0" => { name: "Ana Aluna", role: "Aluno(a)", position: "0" },
            "1" => { user_id: users(:member).id, role: "Orientador(a)", company_id: companies(:one).id, position: "1" },
            "2" => { name: "Bruno Banca", role: "Membro da banca", position: "2" },
            "3" => { name: "", user_id: "", role: "Ignorado", position: "3" }
          }
        }
      }
    end

    item = @owner.curriculum_items.find_by!(title: "Banca de mestrado")
    members = item.curriculum_item_members.ordered
    assert_equal ["Ana Aluna", users(:member).name, "Bruno Banca"], members.map(&:name)
    assert_equal companies(:one), members.second.company
    assert_not item.document_public?

    get edit_curriculum_item_url(item)
    assert_response :success
    assert_select "[data-curriculum-member-row]", minimum: 3

    get public_profile_url(@profile.slug)
    assert_response :success
    assert_select "[data-curriculum-item-id='#{item.id}'] .public-profile-row-note", text: /Ana Aluna · Aluno\(a\); #{users(:member).name} · Orientador\(a\) · #{companies(:one).name}; Bruno Banca/
  end

  test "a private certificate stays off the public profile and its note is shown instead" do
    item = create_item_with_certificate(document_public: false, document_note: "Certificado guardado por conter dados pessoais.")

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "[data-curriculum-item-id='#{item.id}'] [data-public-certificate]", count: 0
    assert_select "[data-curriculum-item-id='#{item.id}'] [data-certificate-note]", text: /dados pessoais/
  end

  test "a public certificate can be opened and the note is not shown" do
    item = create_item_with_certificate(document_public: true, document_note: "Não deve aparecer.")

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "[data-curriculum-item-id='#{item.id}'] [data-public-certificate]", count: 1
    assert_select "[data-certificate-note]", count: 0
  end

  test "no note and a private certificate show nothing about it" do
    item = create_item_with_certificate(document_public: false, document_note: "")

    get public_profile_url(@profile.slug)

    assert_select "[data-curriculum-item-id='#{item.id}'] [data-public-certificate]", count: 0
    assert_select "[data-certificate-note]", count: 0
  end

  test "the owner switches the certificate privacy and writes the note" do
    item = create_item_with_certificate(document_public: true, document_note: nil)
    sign_in @owner

    patch curriculum_item_url(item), params: { curriculum_item: { document_public: "false", document_note: "Disponível sob pedido." } }

    assert_redirected_to curriculum_items_url
    assert_not item.reload.document_public?
    assert_equal "Disponível sob pedido.", item.hidden_document_note
  end

  private

  def create_item_with_certificate(**attributes)
    item = @owner.curriculum_items.create!(title: "Curso com certificado", visibility: :public_record, **attributes)
    item.document.attach(io: StringIO.new("%PDF-1.4 certificado"), filename: "certificado.pdf", content_type: "application/pdf")
    item
  end
end
