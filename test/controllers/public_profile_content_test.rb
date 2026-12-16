require "test_helper"

class PublicProfileContentTest < ActionDispatch::IntegrationTest
  setup do
    @owner = users(:no_company)
    @profile = @owner.create_journey_profile!(
      slug: "perfil-publico-com-conteudo",
      public: true,
      show_research: true,
      show_curriculum: true,
      bio: '<p style="color: white">Apresentação formatada</p>'
    )
    @category = @owner.journey_categories.create!(name: "Formação e produção", color: "#4f46e5", position: 1)
    @education_high = @owner.curriculum_items.create!(
      curriculum_item_type: curriculum_item_types(:education),
      title: "Doutorado",
      description: '<p style="color: white">Formação avançada</p>',
      priority: 10,
      journey_category: @category,
      visibility: :public_record
    )
    @education_low = @owner.curriculum_items.create!(
      curriculum_item_type: curriculum_item_types(:education),
      title: "Graduação",
      priority: 1,
      journey_category: @category,
      visibility: :public_record
    )
    @publication = @owner.curriculum_items.create!(
      curriculum_item_type: curriculum_item_types(:publication),
      title: "Livro publicado",
      priority: 20,
      journey_category: @category,
      visibility: :public_record
    )
    @research = @owner.research_projects.create!(
      title: "Trabalho público",
      summary: "Resumo do trabalho",
      status: :published,
      journey_category: @category,
      visibility: :public_record,
      url: "https://example.org/trabalho"
    )
  end

  test "lists research first and then curriculum by configured type and priority" do
    get public_profile_url(@profile.slug)

    assert_response :success
    titles = css_select(".public-profile-row h3").map { |heading| heading.text.strip }
    assert_equal ["Trabalho público", "Doutorado", "Graduação", "Livro publicado"], titles
    assert_select "[data-curriculum-item-id] h3", count: 3
  end

  test "the profile can be reported from the menu and the footer, while items are reported on their own page" do
    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "button.public-profile-more[aria-label]"
    assert_select "a[href*='reportable_type=JourneyProfile'][href*='reportable_id=#{@profile.id}']", count: 2
    assert_select "a[href*='reportable_type=CurriculumItem']", count: 0
  end

  test "the header numbers match the lists, without e-mail, and with the full biography in About" do
    @owner.update_column(:email, "segredo@example.com")
    @profile.update!(show_email: true, bio: "<p>Bio curta. Lattes: http://lattes.cnpq.br/123456. ORCID: https://orcid.org/0000-0001-2345-6789.</p>")

    get public_profile_url(@profile.slug)

    assert_select ".public-profile-numbers th", text: "Publicações"
    assert_select ".public-profile-numbers tr", text: /Publicações\s*1/
    assert_select ".public-profile-numbers tr", text: /Itens no currículo\s*3/
    assert_not_includes response.body, @owner.anonymized_email
    assert_select "a.public-profile-bio-more[href='#sobre']"
    assert_select "#sobre a[href='http://lattes.cnpq.br/123456'][target=_blank]"
    assert_select ".public-profile-actions a[data-external-link][href='http://lattes.cnpq.br/123456']", text: /Lattes/
    assert_select ".public-profile-actions a[data-external-link][href='https://orcid.org/0000-0001-2345-6789']", text: /ORCID/
  end

  test "links every public work to a public detail page" do
    get public_profile_url(@profile.slug)

    detail_path = public_profile_research_path(@profile.slug, @research)
    assert_select "a[href='#{detail_path}']", minimum: 1

    get detail_path
    assert_response :success
    assert_select "h1", text: @research.title
    assert_select "a[href='#{@research.url}']"
  end

  test "does not expose work details when research is hidden from the profile" do
    @profile.update!(show_research: false)

    get public_profile_research_url(@profile.slug, @research)

    assert_response :not_found
  end

  test "uses the private owner route for works while previewing an unpublished profile" do
    @profile.update!(public: false)
    sign_in @owner

    get my_profile_url

    assert_response :success
    assert_select "a[href='#{research_project_path(@research)}']", minimum: 1
  end

  test "renders journey categories as tabs and does not show the available links card" do
    sign_in @owner

    get my_profile_url

    assert_response :success
    assert_select "[role=tablist] button[role=tab][aria-selected]", text: /Formação/
    assert_select "a[href='#{edit_journey_profile_path}']", count: 1
    assert_select ".public-profile-section", text: /Links disponíveis para adicionar/, count: 0
  end

  test "shows every institution link with the person's role or a pending notice" do
    @profile.update!(show_institutions: true)
    declined_company = Company.create!(name: "Instituto Recusado", created_by: users(:one).id, email: "recusado@example.com", document: "11122233300", document_type: "cnpj", phone: "1130000099", address: "Av Teste", city: "Sao Paulo", city_code: "3550308", zip_code: "01001000", province: "SP", country: "Brasil")
    accepted_link = CompanyUser.create!(user: @owner, company: companies(:one), company_role: company_roles(:one_professor), status: :accepted, initiated_by: :institution)
    pending_link = CompanyUser.create!(user: @owner, company: companies(:two), company_role: company_roles(:two_professor), status: :pending, initiated_by: :institution)
    CompanyUser.create!(user: @owner, company: declined_company, company_role: declined_company.company_roles.find_by!(name: "Professor"), status: :declined, initiated_by: :institution)

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select ".public-profile-institution", text: /#{accepted_link.company.name}/ do
      assert_select "small", text: company_roles(:one_professor).name
    end
    assert_select ".public-profile-institution", text: /#{pending_link.company.name}/ do
      assert_select "small", text: I18n.t("journey.public_profile.institution_pending")
    end
    assert_not_includes response.body, declined_company.name
  end

  test "selects publications as the default journey category" do
    publications = @owner.journey_categories.create!(
      name: "Publica\u00e7\u00f5es",
      color: "#7c3aed",
      position: 2
    )
    @publication.update!(journey_category: publications)

    get public_profile_url(@profile.slug)

    assert_select "[role=tablist] button[role=tab]:first-child#journey-category-#{publications.id}-tab.is-active[aria-selected='true']", text: /Publica\u00e7\u00f5es/
    assert_select "#journey-category-#{publications.id}[role=tabpanel]:not([hidden])"
    assert_select "#journey-category-#{@category.id}[role=tabpanel][hidden]"
    assert_select "#journey-category-#{@category.id}-tab.is-active", count: 0
  end

  test "research rows show where the work was submitted next to the institution, and the authors in order" do
    @research.update!(journal: "Simpósio Brasileiro de Informática na Educação")
    @research.research_institutions.create!(company: companies(:one), position: 0)
    @research.research_contributors.create!(name: "Segunda Autora", position: 1)
    @research.research_contributors.create!(name: "Primeiro Autor", position: 0)

    get public_profile_url(@profile.slug)

    assert_select "[data-research-project-id='#{@research.id}']" do
      assert_select "[data-research-venue]", text: /Simpósio Brasileiro de Informática na Educação/
      assert_select ".public-profile-tag-text", text: companies(:one).name
      assert_select "[data-research-authors]", text: /Primeiro Autor; Segunda Autora/
    end
  end

  test "only public and published research and only public résumé items reach the public profile" do
    draft = @owner.research_projects.create!(title: "Pesquisa pública ainda em redação", status: :writing, visibility: :public_record, journey_category: @category)
    hidden = @owner.research_projects.create!(title: "Pesquisa publicada mas privada", status: :published, visibility: :private_record, journey_category: @category)
    followers = @owner.curriculum_items.create!(curriculum_item_type: curriculum_item_types(:education), title: "Item só para seguidores", journey_category: @category, visibility: :followers_only)
    private_item = @owner.curriculum_items.create!(curriculum_item_type: curriculum_item_types(:education), title: "Item privado", journey_category: @category, visibility: :private_record)

    get public_profile_url(@profile.slug)

    assert_response :success
    assert_select "[data-research-project-id='#{@research.id}']"
    [draft, hidden].each { |project| assert_select "[data-research-project-id='#{project.id}']", false }
    [followers, private_item].each { |item| assert_select "[data-curriculum-item-id='#{item.id}']", false }
    assert_no_match "Pesquisa pública ainda em redação", response.body

    get public_profile_research_url(@profile.slug, draft)
    assert_response :not_found
  end
end
