require "test_helper"

class ReadingCirclesControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  setup do
    @user = users(:one)
    @research_project = @user.research_projects.create!(title: "Projeto com roda de leitura")
    sign_in @user
  end

  test "a researcher creates a reading circle linked to the research, with the text attached" do
    file = Rack::Test::UploadedFile.new(StringIO.new("%PDF-1.4 texto"), "application/pdf", original_filename: "texto.pdf")

    assert_difference "ReadingCircle.count", 1 do
      post research_project_reading_circles_url(@research_project), params: {
        reading_circle: { title: "Leitura de Freire", description: "<p>Ler o capítulo 2</p>", open_link_enabled: "1", files: [file] }
      }
    end

    circle = ReadingCircle.last
    assert_redirected_to research_project_reading_circle_url(@research_project, circle)
    assert_equal @research_project, circle.research_project
    assert circle.open_link_enabled?
    assert circle.public_token.present?
  end

  test "the research page lists its reading circles" do
    @research_project.reading_circles.create!(title: "Roda listada")

    get research_project_url(@research_project)

    assert_response :success
    assert_match "Roda listada", @response.body
  end

  test "inviting a participant e-mails them their personal link" do
    circle = @research_project.reading_circles.create!(title: "Roda")

    assert_emails 1 do
      post research_project_reading_circle_reading_circle_participants_url(@research_project, circle), params: {
        reading_circle_participant: { name: "Convidada", email: "convidada@example.com" }
      }
    end

    participant = circle.reading_circle_participants.last
    assert participant.invited?
    assert_match reading_circle_portal_path(participant.token), ActionMailer::Base.deliveries.last.text_part.body.to_s
  end

  test "closing the circle records the conclusion and blocks new analyses" do
    circle = @research_project.reading_circles.create!(title: "Roda")
    participant = circle.reading_circle_participants.create!(name: "Leitor", email: "leitor@example.com", source: :invited)

    patch close_research_project_reading_circle_url(@research_project, circle), params: { reading_circle: { conclusion: "<p>Síntese final</p>" } }

    assert circle.reload.closed?
    assert_equal "<p>Síntese final</p>", circle.conclusion

    sign_out @user
    patch reading_circle_portal_url(participant.token), params: { reading_circle_analysis: { body: "Tarde demais" } }
    assert_redirected_to reading_circle_portal_url(participant.token)
    assert_nil participant.reload.reading_circle_analysis

    get reading_circle_portal_url(participant.token)
    assert_match "Síntese final", @response.body
  end

  test "the mine page lists circles I manage and circles I take part in" do
    @research_project.reading_circles.create!(title: "Roda que gerencio")
    other_project = users(:admin).research_projects.create!(title: "Projeto de outra pessoa")
    other_circle = other_project.reading_circles.create!(title: "Roda em que participo")
    participant = other_circle.reading_circle_participants.create!(name: @user.name, email: @user.email, user: @user, source: :invited)

    get mine_reading_circles_url

    assert_response :success
    assert_match "Roda que gerencio", @response.body
    assert_match "Roda em que participo", @response.body
    assert_select "a[href=?]", reading_circle_portal_path(participant.token)
  end

  test "someone outside the research cannot manage its circles" do
    other_project = users(:admin).research_projects.create!(title: "Projeto alheio")
    circle = other_project.reading_circles.create!(title: "Roda alheia")

    get research_project_reading_circle_url(other_project, circle)

    assert_response :not_found
  end

  test "prints the analyses, with names or anonymized" do
    circle = @research_project.reading_circles.create!(title: "Roda impressa")
    participant = circle.reading_circle_participants.create!(name: "Maria Leitora", email: "maria@example.com", source: :invited)
    participant.create_reading_circle_analysis!(body: "<p>Minha análise ✓ com emoji 📚</p>")
    participant.update!(submitted_at: Time.current, status: :active)
    circle.close!("<p>Conclusão</p>")

    get report_pdf_research_project_reading_circle_url(@research_project, circle)
    assert_response :success
    assert_equal "application/pdf", @response.media_type
    assert_includes pdf_text(@response.body), "Maria Leitora"

    get report_pdf_research_project_reading_circle_url(@research_project, circle, anonymize: 1)
    assert_response :success
    text = pdf_text(@response.body)
    assert_not_includes text, "Maria Leitora"
    assert_not_includes text, "maria@example.com"
    assert_includes text, "Participante 1"
  end

  private

  # Text drawn by Prawn's built-in fonts: hex strings inside TJ arrays, in Windows-1252.
  def pdf_text(data)
    data.scan(/\[(.*?)\]\s*TJ/m).map do |(array)|
      array.scan(/<([0-9a-f]+)>/i).map { |(hex)| [hex].pack("H*") }.join.force_encoding("Windows-1252").encode("UTF-8")
    end.join("\n")
  end
end
