require "test_helper"

class RichTextContentTest < ActiveSupport::TestCase
  test "discussion and comment reject editor html without visible content" do
    discussion = Discussion.new(user: users(:member), title: "Vazio", body: "<p>&nbsp;</p>")
    refute discussion.valid?
    assert discussion.errors.of_kind?(:body, :blank)

    valid_discussion = Discussion.create!(user: users(:member), title: "Com conte?do", body: "<p>Conte?do</p>")
    comment = DiscussionComment.new(discussion: valid_discussion, user: users(:member), body: "<p><br></p>")
    refute comment.valid?
    assert comment.errors.of_kind?(:body, :blank)
  end
end
