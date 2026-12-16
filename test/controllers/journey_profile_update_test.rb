require "test_helper"

class JourneyProfileUpdateTest < ActionDispatch::IntegrationTest
  test "form uses patch and creates the profile on first save" do
    user = users(:no_company)
    assert_nil user.journey_profile
    sign_in user

    get edit_journey_profile_url

    assert_response :success
    assert_select "form[action='#{journey_profile_path}'][method='post']" do
      assert_select "input[name='_method'][value='patch']"
    end

    assert_difference "JourneyProfile.count", 1 do
      patch journey_profile_url, params: {
        journey_profile: {
          slug: "meu-perfil-academico",
          headline: "Pesquisadora",
          bio: "Pesquisa e extensão",
          public: true,
          show_email: false,
          show_institutions: true,
          show_research: true,
          show_curriculum: true,
          show_links: true,
          profile_links_attributes: {
            "1786582855838_767" => {
              profile_link_type_id: profile_link_types(:orcid).id,
              label: "ORCID acad?mico",
              url: "orcid.org/0000-0001",
              position: 0
            }
          }
        }
      }
    end

    profile = user.reload.journey_profile
    assert_redirected_to journey_url
    assert_equal "meu-perfil-academico", profile.slug
    assert_equal "Pesquisadora", profile.headline
    assert profile.public?
    assert profile.show_links?
    assert_equal "https://orcid.org/0000-0001", profile.profile_links.first.url
    assert_equal "ORCID acad?mico", profile.profile_links.first.label
  end

  test "link field accepts an address without protocol in the browser form" do
    user = users(:no_company)
    user.create_journey_profile!(slug: "perfil-com-link")
    sign_in user

    get edit_journey_profile_url

    assert_response :success
    assert_select "input[name*='[profile_links_attributes]'][name$='[url]'][type='text']"
  end

  test "existing profile link can be removed" do
    user = users(:no_company)
    profile = user.create_journey_profile!(slug: "perfil-remover-link")
    link = profile.profile_links.create!(profile_link_type: profile_link_types(:orcid), url: "https://orcid.org/0000-0001")
    sign_in user

    assert_difference("JourneyProfileLink.count", -1) do
      patch journey_profile_url, params: {
        journey_profile: {
          slug: profile.slug,
          profile_links_attributes: { "0" => { id: link.id, _destroy: "1" } }
        }
      }
    end

    assert_redirected_to journey_url
  end

  test "existing profile is updated" do
    user = users(:no_company)
    profile = user.create_journey_profile!(slug: "perfil-anterior", headline: "Título anterior")
    sign_in user

    assert_no_difference "JourneyProfile.count" do
      patch journey_profile_url, params: {
        journey_profile: {
          slug: "perfil-atualizado",
          headline: "Título atualizado",
          bio: "Nova apresentação"
        }
      }
    end

    assert_redirected_to journey_url
    assert_equal "perfil-atualizado", profile.reload.slug
    assert_equal "Título atualizado", profile.headline
    assert_equal "Nova apresentação", profile.bio
  end

  test "saved links are listed in the form and can be removed" do
    user = users(:no_company)
    profile = user.create_journey_profile!(slug: "perfil-com-links")
    link = profile.profile_links.create!(profile_link_type: profile_link_types(:orcid), url: "https://orcid.org/0000-0002", position: 0)
    sign_in user

    get edit_journey_profile_url

    assert_response :success
    assert_select "[data-nested-form-target='container'] input[name*='[profile_links_attributes]'][name$='[url]'][value='https://orcid.org/0000-0002']"
    assert_select "[data-nested-form-target='container'] [data-action='nested-form#remove']", 1

    patch journey_profile_url, params: { journey_profile: { slug: profile.slug,
      profile_links_attributes: { "0" => { id: link.id, profile_link_type_id: link.profile_link_type_id, url: link.url, position: 0, _destroy: "1" } } } }

    assert_redirected_to journey_url
    assert_empty profile.reload.profile_links
  end

  test "links written in the bio are listed and leave the bio when saved" do
    user = users(:no_company)
    profile = user.create_journey_profile!(slug: "perfil-bio", bio: "Pesquisadora.\nORCID: https://orcid.org/0000-0003\nLattes http://lattes.cnpq.br/123 atualizado")
    sign_in user

    get edit_journey_profile_url

    assert_response :success
    assert_select "[data-nested-form-target='container'] input[name$='[from_bio]']", 2
    assert_select "[data-nested-form-target='container'] input[name$='[url]'][value='https://orcid.org/0000-0003']"

    patch journey_profile_url, params: { journey_profile: { slug: profile.slug, bio: profile.bio, profile_links_attributes: {
      "0" => { profile_link_type_id: profile_link_types(:orcid).id, url: "https://orcid.org/0000-0003", position: 1, from_bio: "https://orcid.org/0000-0003" },
      "1" => { profile_link_type_id: profile_link_types(:lattes).id, url: "http://lattes.cnpq.br/123", position: 2, from_bio: "http://lattes.cnpq.br/123", _destroy: "1" }
    } } }

    assert_redirected_to journey_url
    profile.reload
    assert_equal ["https://orcid.org/0000-0003"], profile.profile_links.map(&:url)
    assert_equal "Pesquisadora.\nLattes atualizado", profile.bio
  end

  test "links in a bio written in the editor leave no leftovers" do
    user = users(:no_company)
    bio = "<p>Pesquisador.</p>\n<p> </p>\n<p>Lattes: http://lattes.cnpq.br/123. ORCID: https://orcid.org/0000-0004.</p>"
    profile = user.create_journey_profile!(slug: "perfil-html", bio: bio)
    sign_in user

    patch journey_profile_url, params: { journey_profile: { slug: profile.slug, bio: bio, profile_links_attributes: {
      "0" => { profile_link_type_id: profile_link_types(:lattes).id, url: "http://lattes.cnpq.br/123", position: 1, from_bio: "http://lattes.cnpq.br/123" },
      "1" => { profile_link_type_id: profile_link_types(:orcid).id, url: "https://orcid.org/0000-0004", position: 2, from_bio: "https://orcid.org/0000-0004" }
    } } }

    assert_redirected_to journey_url
    assert_equal "<p>Pesquisador.</p>", profile.reload.bio.gsub(/\s+/, " ").strip
    assert_equal 2, profile.profile_links.count
  end
end
