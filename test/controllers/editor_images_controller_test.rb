require "test_helper"

class EditorImagesControllerTest < ActionDispatch::IntegrationTest
  test "a signed-in user sends an image from any editor and gets its link" do
    sign_in users(:member)
    upload = fixture_file_upload(Rails.root.join("test.jpg"), "image/jpeg")

    assert_difference -> { EditorImage.count }, 1 do
      post editor_images_url, params: { file: upload }, as: :multipart_form
    end

    assert_response :created
    location = JSON.parse(response.body)["location"]
    assert_match %r{\A/rails/active_storage/blobs/}, location
    assert_equal users(:member), EditorImage.last.user
  end

  test "files that are not accepted images are refused" do
    sign_in users(:member)

    assert_no_difference -> { EditorImage.count } do
      post editor_images_url, params: { file: fixture_file_upload(Rails.root.join("test.jpg"), "image/svg+xml") }
    end
    assert_response :unprocessable_entity
  end

  test "visitors cannot send images" do
    assert_no_difference -> { EditorImage.count } do
      post editor_images_url, params: { file: fixture_file_upload(Rails.root.join("test.jpg"), "image/jpeg") }
    end
    assert_response :redirect
  end
end
