require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "rich text keeps formatting and removes unsafe markup" do
    html = rich_text_content('<p style="text-align: center"><strong>Bem-vindo</strong><script>alert(1)</script></p>')

    assert_includes html, "<strong>Bem-vindo</strong>"
    assert_match(/text-align:\s*center/, html)
    assert_not_includes html, "<script"
  end

  test "rich text keeps embedded images" do
    html = rich_text_content('<p><img src="https://example.com/x.png" alt="Diagrama" width="300"><script>alert(1)</script></p>')

    assert_match(%r{<img src="https://example\.com/x\.png" alt="Diagrama" width="300"}, html)
    assert_not_includes html, "<script"
  end

  test "rich text keeps youtube and vimeo video embeds" do
    html = rich_text_content('<iframe src="https://www.youtube.com/embed/abc123"></iframe><iframe src="https://player.vimeo.com/video/456"></iframe>')

    assert_includes html, '<iframe src="https://www.youtube.com/embed/abc123">'
    assert_includes html, '<iframe src="https://player.vimeo.com/video/456">'
  end

  test "rich text strips iframes from untrusted domains" do
    html = rich_text_content('<p>ok</p><iframe src="https://evil.example.com/phish"></iframe>')

    assert_includes html, "<p>ok</p>"
    assert_not_includes html, "evil.example.com"
    assert_not_includes html, "<iframe"
  end

  test "rich text excerpt removes html" do
    assert_equal "Pesquisa formatada", rich_text_excerpt("<p><strong>Pesquisa</strong> formatada</p>")
  end
end
