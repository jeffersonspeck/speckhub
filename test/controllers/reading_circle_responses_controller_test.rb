require "test_helper"

class ReadingCircleResponsesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @research_project = users(:one).research_projects.create!(title: "Projeto")
    @circle = @research_project.reading_circles.create!(title: "Roda pública", description: "<p>Leia o texto</p>", open_link_enabled: true)
  end

  test "an invited guest reads the circle and sends an analysis with an attachment without signing in" do
    participant = @circle.reading_circle_participants.create!(name: "Convidado", email: "convidado@example.com", source: :invited)
    file = Rack::Test::UploadedFile.new(StringIO.new("minhas notas"), "text/plain", original_filename: "notas.txt")

    get reading_circle_portal_url(participant.token)
    assert_response :success
    assert_match "Leia o texto", @response.body

    patch reading_circle_portal_url(participant.token), params: { reading_circle_analysis: { body: "<p>Minha leitura</p>", attachments: [file] } }

    assert_redirected_to reading_circle_portal_url(participant.token)
    analysis = participant.reload.reading_circle_analysis
    assert_equal "<p>Minha leitura</p>", analysis.body
    assert_equal ["notas.txt"], analysis.attachments.map { |attachment| attachment.filename.to_s }
    assert participant.submitted?
  end

  test "editing the analysis keeps the stored attachments unless marked for removal" do
    participant = @circle.reading_circle_participants.create!(name: "Convidado", email: "convidado@example.com", source: :invited)
    analysis = participant.create_reading_circle_analysis!(body: "Primeira")
    analysis.attachments.attach(io: StringIO.new("a"), filename: "a.txt", content_type: "text/plain")

    patch reading_circle_portal_url(participant.token), params: { reading_circle_analysis: { body: "Segunda", attachments: [""] } }
    assert_equal ["a.txt"], analysis.reload.attachments.map { |attachment| attachment.filename.to_s }

    patch reading_circle_portal_url(participant.token), params: { reading_circle_analysis: { body: "Terceira", attachments: [""], remove_attachments: [analysis.attachments.first.id] } }
    assert_empty analysis.reload.attachments
    assert_equal "Terceira", analysis.body
  end

  test "an empty analysis is refused" do
    participant = @circle.reading_circle_participants.create!(name: "Convidado", email: "convidado@example.com", source: :invited)

    patch reading_circle_portal_url(participant.token), params: { reading_circle_analysis: { body: "<p>&nbsp;</p>" } }

    assert_response :unprocessable_entity
    assert_nil participant.reload.submitted_at
  end

  test "anyone with the open link joins, sends an analysis and gets a personal link" do
    get reading_circle_open_link_url(@circle.public_token)
    assert_response :success

    assert_difference "ReadingCircleParticipant.count", 1 do
      post reading_circle_open_link_url(@circle.public_token), params: {
        reading_circle_participant: { name: "Visitante", email: "" },
        reading_circle_analysis: { body: "<p>Análise pelo link</p>" }
      }
    end

    participant = ReadingCircleParticipant.last
    assert participant.open_link?
    assert participant.submitted?
    assert_redirected_to reading_circle_portal_url(participant.token)
  end

  test "the open link does not work once disabled, and personal links keep working" do
    participant = @circle.reading_circle_participants.create!(name: "Já participa", source: :open_link)
    @circle.update!(open_link_enabled: false)

    get reading_circle_open_link_url(@circle.public_token)
    assert_response :not_found

    get reading_circle_portal_url(participant.token)
    assert_response :success
  end

  test "a removed participant's link stops working" do
    participant = @circle.reading_circle_participants.create!(name: "Removido", email: "r@example.com", source: :invited, status: :removed)

    get reading_circle_portal_url(participant.token)

    assert_response :not_found
  end
end
