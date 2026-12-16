require "application_system_test_case"

class CertificateTemplatesTest < ApplicationSystemTestCase
  setup do
    @certificate_template = certificate_templates(:one)
  end

  test "visiting the index" do
    visit certificate_templates_url
    assert_selector "h1", text: "Certificate templates"
  end

  test "should create certificate template" do
    visit certificate_templates_url
    click_on "New certificate template"

    fill_in "Background image", with: @certificate_template.background_image
    fill_in "Company", with: @certificate_template.company_id
    fill_in "Created by", with: @certificate_template.created_by
    fill_in "Description", with: @certificate_template.description
    check "Is public" if @certificate_template.is_public
    fill_in "Layout structure", with: @certificate_template.layout_structure
    fill_in "Name", with: @certificate_template.name
    fill_in "User", with: @certificate_template.user_id
    click_on "Create Certificate template"

    assert_text "Certificate template was successfully created"
    click_on "Back"
  end

  test "should update Certificate template" do
    visit certificate_template_url(@certificate_template)
    click_on "Edit this certificate template", match: :first

    fill_in "Background image", with: @certificate_template.background_image
    fill_in "Company", with: @certificate_template.company_id
    fill_in "Created by", with: @certificate_template.created_by
    fill_in "Description", with: @certificate_template.description
    check "Is public" if @certificate_template.is_public
    fill_in "Layout structure", with: @certificate_template.layout_structure
    fill_in "Name", with: @certificate_template.name
    fill_in "User", with: @certificate_template.user_id
    click_on "Update Certificate template"

    assert_text "Certificate template was successfully updated"
    click_on "Back"
  end

  test "should destroy Certificate template" do
    visit certificate_template_url(@certificate_template)
    click_on "Destroy this certificate template", match: :first

    assert_text "Certificate template was successfully destroyed"
  end
end
