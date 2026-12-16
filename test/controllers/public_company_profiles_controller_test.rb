require "test_helper"

class PublicCompanyProfilesControllerTest < ActionDispatch::IntegrationTest
  test "company creator appears as a public member" do
    creator = users(:no_company)
    profile = creator.create_journey_profile!(slug: "criador-publico", public: true)
    company = Company.create!(
      creator: creator,
      name: "Instituição com Criador Público",
      email: "instituicao-publica@example.com",
      phone: "11988887777",
      address: "Rua Pública",
      city: "São Paulo",
      city_code: "3550308",
      zip_code: "01000000",
      province: "SP",
      country: "Brasil",
      document: "88888888000188",
      document_type: :cnpj
    )

    get public_company_profile_url(company.slug)

    assert_response :success
    assert_select "a[href='#{public_profile_path(profile.slug)}']", text: /#{Regexp.escape(creator.name)}/
    assert_includes response.body, CompanyRole::OWNER_NAME
  end
end
