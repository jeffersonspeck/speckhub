require "test_helper"

class MessageTest < ActiveSupport::TestCase
  test "requires a body" do
    message = Message.new(sender: users(:one), recipient: users(:two))

    assert_not message.valid?
    assert message.errors.of_kind?(:body, :blank)
  end

  test "recipient must differ from sender" do
    message = Message.new(sender: users(:one), recipient: users(:one), body: "Olá!")

    assert_not message.valid?
    assert message.errors.of_kind?(:recipient_id, :invalid)
  end

  test "creates a notification for the recipient on send" do
    sender = users(:one)
    recipient = users(:two)

    assert_difference("Notification.count", 1) do
      Message.create!(sender: sender, recipient: recipient, body: "Olá, tudo bem?")
    end

    notification = Notification.last
    assert_equal recipient, notification.user
    assert_equal sender, notification.actor
    assert_equal "direct_message", notification.kind
  end
end
