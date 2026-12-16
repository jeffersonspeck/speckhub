require "application_system_test_case"

class CompanyUsersTest < ApplicationSystemTestCase
  setup do
    @company_user = company_users(:one)
  end

  test "visiting the index" do
    visit company_users_url
    assert_selector "h1", text: "Company users"
  end

  test "should create company user" do
    visit company_users_url
    click_on "New company user"

    fill_in "Company", with: @company_user.company_id
    fill_in "Role", with: @company_user.role
    fill_in "User", with: @company_user.user_id
    click_on "Create Company user"

    assert_text "Company user was successfully created"
    click_on "Back"
  end

  test "should update Company user" do
    visit company_user_url(@company_user)
    click_on "Edit this company user", match: :first

    fill_in "Company", with: @company_user.company_id
    fill_in "Role", with: @company_user.role
    fill_in "User", with: @company_user.user_id
    click_on "Update Company user"

    assert_text "Company user was successfully updated"
    click_on "Back"
  end

  test "should destroy Company user" do
    visit company_user_url(@company_user)
    click_on "Destroy this company user", match: :first

    assert_text "Company user was successfully destroyed"
  end
end
