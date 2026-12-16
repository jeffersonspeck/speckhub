require "test_helper"

class ResearchProjectImagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @research_project = @user.research_projects.create!(title: "Projeto com imagens")
  end

  test "owner uploads an image and gets back its url" do
    sign_in @user
    upload = fixture_file_upload(Rails.root.join("test.jpg"), "image/jpeg")

    assert_difference -> { @research_project.files.count }, 1 do
      post research_project_images_url(@research_project), params: { file: upload }
    end

    assert_response :success
    json = JSON.parse(@response.body)
    assert_match %r{\A/rails/active_storage/}, json["location"]
  end

  test "uploading a non-image file is rejected" do
    sign_in @user
    upload = fixture_file_upload(Rails.root.join("test.jpg"), "application/pdf")

    assert_no_difference -> { @research_project.files.count } do
      post research_project_images_url(@research_project), params: { file: upload }
    end

    assert_response :unprocessable_entity
  end

  test "listing returns only image attachments already on the project" do
    sign_in @user
    @research_project.files.attach(io: File.open(Rails.root.join("test.jpg")), filename: "foto.jpg", content_type: "image/jpeg")

    get research_project_images_url(@research_project), as: :json

    assert_response :success
    json = JSON.parse(@response.body)
    assert_equal 1, json["images"].length
    assert_equal "foto.jpg", json["images"].first["name"]
  end

  test "a user with no access to the project cannot list or upload its images" do
    other_user = users(:two)
    sign_in other_user

    get research_project_images_url(@research_project), as: :json
    assert_response :not_found
  end
end
