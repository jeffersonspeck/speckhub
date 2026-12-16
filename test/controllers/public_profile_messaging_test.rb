require "test_helper"

class PublicProfileMessagingTest < ActionDispatch::IntegrationTest
  setup do
    @owner = users(:no_company)
    @profile = @owner.create_journey_profile!(slug: "perfil-com-mensagem", public: true)
  end

  test "shows the send message action to a signed-in visitor" do
    sign_in users(:one)

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "button[data-message-composer-user-id-param='#{@owner.id}']"
  end

  test "hides the send message action from anonymous visitors" do
    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "button[data-message-composer-user-id-param]", count: 0
  end

  test "hides the send message action on the owner's own profile" do
    sign_in @owner

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "button[data-message-composer-user-id-param]", count: 0
  end
end
