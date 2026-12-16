require "test_helper"

class MessagesControllerTest < ActionDispatch::IntegrationTest
  test "sends a message that lands in the recipient inbox" do
    sender = users(:one)
    recipient = users(:two)
    sign_in sender

    assert_difference "Message.count", 1 do
      post messages_url, params: { message: { recipient_id: recipient.id, body: "Podemos colaborar nessa pesquisa?" } }
    end

    assert_redirected_to messages_url
    message = Message.last
    assert_equal sender, message.sender
    assert_equal recipient, message.recipient
  end

  test "does not send a blank message" do
    sender = users(:one)
    recipient = users(:two)
    sign_in sender

    assert_no_difference "Message.count" do
      post messages_url, params: { message: { recipient_id: recipient.id, body: "" } }
    end

    assert_redirected_to messages_url
  end

  test "inbox lists received messages and marks them read" do
    sender = users(:one)
    recipient = users(:two)
    message = Message.create!(sender: sender, recipient: recipient, body: "Oi!")
    sign_in recipient

    get messages_url

    assert_response :success
    assert_select "p", text: /Oi!/
    assert_predicate message.reload, :read?
  end

  test "requires authentication" do
    recipient = users(:two)

    post messages_url, params: { message: { recipient_id: recipient.id, body: "Oi" } }

    assert_redirected_to new_user_session_url
  end
end
