require "test_helper"

class NavigationFavoritesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:member)
    sign_in @user
  end

  test "toggling a valid key creates then removes a favorite" do
    assert_difference("NavigationFavorite.count", 1) do
      post toggle_navigation_favorite_url, params: { key: "research_projects" }
    end
    assert @user.navigation_favorites.exists?(key: "research_projects")

    assert_difference("NavigationFavorite.count", -1) do
      post toggle_navigation_favorite_url, params: { key: "research_projects" }
    end
    assert_not @user.navigation_favorites.exists?(key: "research_projects")
  end

  test "toggling an unknown key is rejected" do
    assert_no_difference("NavigationFavorite.count") do
      post toggle_navigation_favorite_url, params: { key: "not-a-real-item" }
    end
    assert_redirected_to painel_url
  end

  test "favoriting research collaborations and delphi sidebar items works" do
    assert_difference("NavigationFavorite.count", 1) do
      post toggle_navigation_favorite_url, params: { key: "research_contributors_mine" }
    end
    assert @user.navigation_favorites.exists?(key: "research_contributors_mine")

    assert_difference("NavigationFavorite.count", 1) do
      post toggle_navigation_favorite_url, params: { key: "delphi_mine" }
    end
    assert @user.navigation_favorites.exists?(key: "delphi_mine")
  end

  test "another user's favorites are independent" do
    other = users(:two)
    other.navigation_favorites.create!(key: "timeline")

    post toggle_navigation_favorite_url, params: { key: "timeline" }

    assert @user.navigation_favorites.exists?(key: "timeline")
    assert other.navigation_favorites.exists?(key: "timeline")
  end
end
