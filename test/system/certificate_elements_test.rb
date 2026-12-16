require "application_system_test_case"

class CertificateElementsTest < ApplicationSystemTestCase
  setup do
    @certificate_element = certificate_elements(:one)
  end

  test "visiting the index" do
    visit certificate_elements_url
    assert_selector "h1", text: "Certificate elements"
  end

  test "should create certificate element" do
    visit certificate_elements_url
    click_on "New certificate element"

    check "Active" if @certificate_element.active
    fill_in "Code", with: @certificate_element.code
    fill_in "Description", with: @certificate_element.description
    fill_in "Example text", with: @certificate_element.example_text
    check "Is textual" if @certificate_element.is_textual
    fill_in "Name", with: @certificate_element.name
    click_on "Create Certificate element"

    assert_text "Certificate element was successfully created"
    click_on "Back"
  end

  test "should update Certificate element" do
    visit certificate_element_url(@certificate_element)
    click_on "Edit this certificate element", match: :first

    check "Active" if @certificate_element.active
    fill_in "Code", with: @certificate_element.code
    fill_in "Description", with: @certificate_element.description
    fill_in "Example text", with: @certificate_element.example_text
    check "Is textual" if @certificate_element.is_textual
    fill_in "Name", with: @certificate_element.name
    click_on "Update Certificate element"

    assert_text "Certificate element was successfully updated"
    click_on "Back"
  end

  test "should destroy Certificate element" do
    visit certificate_element_url(@certificate_element)
    click_on "Destroy this certificate element", match: :first

    assert_text "Certificate element was successfully destroyed"
  end
end
