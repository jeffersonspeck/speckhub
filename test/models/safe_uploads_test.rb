require "test_helper"

class SafeUploadsTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
  end

  test "research files accept documents and reject pages and scripts" do
    project = ResearchProject.new(user: @user, title: "Arquivos")
    project.files.attach(io: StringIO.new("%PDF-1.4\n%%EOF"), filename: "artigo.pdf", content_type: "application/pdf")
    assert project.valid?, project.errors.full_messages.to_sentence

    project.files.attach(io: StringIO.new("<html><script>alert(1)</script></html>"), filename: "pagina.pdf", content_type: "application/pdf")
    assert_not project.valid?
    assert project.errors.added?(:files, :file_type_not_allowed, filename: "pagina.pdf")
  end

  test "attachments are limited in size" do
    project = ResearchProject.new(user: @user, title: "Grande")
    project.files.attach(io: StringIO.new("x"), filename: "dados.txt", content_type: "text/plain")
    project.files.first.blob.byte_size = 26.megabytes

    assert_not project.valid?
    assert project.errors.added?(:files, :file_too_large, filename: "dados.txt", size: 25)
  end

  test "curriculum documents reject SVG" do
    item = CurriculumItem.new
    item.document.attach(io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'><script>alert(1)</script></svg>"), filename: "c.svg", content_type: "image/svg+xml")
    item.valid?
    assert item.errors.added?(:document, :file_type_not_allowed, filename: "c.svg")
  end

  test "uploaders refuse SVG logos, HTML attachments and non-image photos" do
    assert_not_includes CompanyLogoUploader.new.extension_allowlist, "svg"
    assert_not_includes AttachmentUploader.new.extension_allowlist, "html"
    assert_equal %w[jpg jpeg png webp gif], UserPhotoUploader.new.extension_allowlist
    assert_equal 5.megabytes, UserPhotoUploader.new.size_range.max
    assert ApplicationUploader.new.size_range.max <= 20.megabytes
  end

  test "a user photo upload with an HTML file is rejected" do
    Tempfile.create(["foto", ".html"]) do |tmp|
      tmp.write("<html></html>")
      tmp.flush
      @user.photo = Rack::Test::UploadedFile.new(tmp.path, "text/html")
    end
    assert_not @user.valid?
    assert @user.errors[:photo].any?
  end
end
