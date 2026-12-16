require "test_helper"
require "rake"

class InlineImagesTest < ActiveSupport::TestCase
  PNG = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==".freeze

  test "base64 images become stored files and the text keeps only the link" do
    html = %(<p>Antes</p><p><img src="data:image/png;base64,#{PNG}"></p>)

    result = assert_difference(-> { EditorImage.count }, 1) { InlineImages.extract(html, user: users(:member)) }

    assert_not_includes result, "base64"
    assert_match %r{<img src="/rails/active_storage/blobs/[^"]+">}, result
    assert_includes result, "<p>Antes</p>"
    image = EditorImage.last
    assert_equal "image/png", image.file.content_type
    assert_equal users(:member), image.user
  end

  test "images of other types or that do not decode are removed" do
    html = %(<p><img src="data:image/svg+xml;base64,PHN2Zz48L3N2Zz4="><img src="data:image/png;base64,%%%"></p><p>texto</p>)

    result = assert_no_difference(-> { EditorImage.count }) { InlineImages.extract(html) }

    assert_equal "<p></p><p>texto</p>", result
  end

  test "text without embedded images is left as it is" do
    html = %(<p><img src="/rails/active_storage/blobs/x/foto.png"> data:image/ sem imagem</p>)
    assert_equal html, InlineImages.extract(html)
    assert_equal "texto", InlineImages.extract("texto")
  end

  test "any record converts embedded images before it is saved" do
    Current.user = users(:member)
    discussion = Discussion.create!(user: users(:member), title: "Com imagem colada", body: %(<p>Veja <img src="data:image/png;base64,#{PNG}"></p>))

    assert_not_includes discussion.reload.body, "base64"
    assert_includes discussion.body, "/rails/active_storage/blobs/"
    assert_equal users(:member), EditorImage.last.user
  ensure
    Current.reset
  end

  test "the cleanup task converts what was already saved" do
    discussion = Discussion.create!(user: users(:member), title: "Antiga", body: "<p>x</p>")
    discussion.update_column(:body, %(<p><img src="data:image/png;base64,#{PNG}"></p>))
    Rails.application.load_tasks unless Rake::Task.task_defined?("editor_images:extract_inline")

    assert_output(/discussions.body: 1/) { Rake::Task["editor_images:extract_inline"].execute }

    assert_not_includes discussion.reload.body, "base64"
    assert_equal users(:member), EditorImage.last.user
  end
end
