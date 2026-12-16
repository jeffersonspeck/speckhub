require "application_system_test_case"

class EventsTest < ApplicationSystemTestCase
  setup do
    @event = events(:one)
  end

  test "visiting the index" do
    visit events_url
    assert_selector "h1", text: "Events"
  end

  test "should create event" do
    visit events_url
    click_on "New event"

    fill_in "Address", with: @event.address
    fill_in "Address number", with: @event.address_number
    fill_in "Address obs", with: @event.address_obs
    fill_in "City", with: @event.city
    fill_in "City code", with: @event.city_code
    fill_in "Company", with: @event.company_id
    fill_in "Contact email", with: @event.contact_email
    fill_in "Contact phone", with: @event.contact_phone
    fill_in "Country", with: @event.country
    fill_in "Created by", with: @event.created_by
    fill_in "Description", with: @event.description
    fill_in "End date", with: @event.end_date
    check "Is online" if @event.is_online
    fill_in "Name", with: @event.name
    fill_in "Neighborhood", with: @event.neighborhood
    fill_in "Online link", with: @event.online_link
    fill_in "Province", with: @event.province
    fill_in "Start date", with: @event.start_date
    fill_in "Venue name", with: @event.venue_name
    fill_in "Zip code", with: @event.zip_code
    click_on "Create Event"

    assert_text "Event was successfully created"
    click_on "Back"
  end

  test "should update Event" do
    visit event_url(@event)
    click_on "Edit this event", match: :first

    fill_in "Address", with: @event.address
    fill_in "Address number", with: @event.address_number
    fill_in "Address obs", with: @event.address_obs
    fill_in "City", with: @event.city
    fill_in "City code", with: @event.city_code
    fill_in "Company", with: @event.company_id
    fill_in "Contact email", with: @event.contact_email
    fill_in "Contact phone", with: @event.contact_phone
    fill_in "Country", with: @event.country
    fill_in "Created by", with: @event.created_by
    fill_in "Description", with: @event.description
    fill_in "End date", with: @event.end_date.to_s
    check "Is online" if @event.is_online
    fill_in "Name", with: @event.name
    fill_in "Neighborhood", with: @event.neighborhood
    fill_in "Online link", with: @event.online_link
    fill_in "Province", with: @event.province
    fill_in "Start date", with: @event.start_date.to_s
    fill_in "Venue name", with: @event.venue_name
    fill_in "Zip code", with: @event.zip_code
    click_on "Update Event"

    assert_text "Event was successfully updated"
    click_on "Back"
  end

  test "should destroy Event" do
    visit event_url(@event)
    click_on "Destroy this event", match: :first

    assert_text "Event was successfully destroyed"
  end
end
