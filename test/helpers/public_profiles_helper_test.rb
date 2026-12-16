require "test_helper"

class PublicProfilesHelperTest < ActionView::TestCase
  include Rails.application.routes.url_helpers

  def item(**attributes)
    CurriculumItem.new({ title: "Item" }.merge(attributes))
  end

  test "dates saved for a whole year show only the year, and items without an end are ongoing" do
    assert_equal "2025", public_profile_period(item(started_on: Date.new(2025, 1, 1), ended_on: Date.new(2025, 12, 31)))
    assert_equal "2006–2010", public_profile_period(item(started_on: Date.new(2006, 1, 1), ended_on: Date.new(2010, 12, 31)))
    assert_equal "Em andamento", public_profile_period(item(started_on: Date.new(2026, 1, 1)))
    assert_equal "Em andamento", public_profile_period(item(started_on: Date.new(2024, 1, 1), ended_on: Date.current + 30))
    assert_equal "03/2024", public_profile_period(item(ended_on: Date.new(2024, 3, 15)))
    assert_nil public_profile_period(item)
  end

  test "the general Lattes or ORCID page is not the proof of an item" do
    assert_nil public_profile_proof_url(item(credential_url: "http://lattes.cnpq.br/5616674695113828"))
    assert_nil public_profile_proof_url(item(credential_url: "https://orcid.org/0009-0009-3964-9185"))
    assert_nil public_profile_proof_url(item)
    assert_equal "https://coursera.org/verify/ABC", public_profile_proof_url(item(credential_url: "https://coursera.org/verify/ABC"))
  end

  test "language is guessed from the title and tab names are shortened" do
    assert_equal "PT", public_profile_language("Minecraft na Educação em Engenharia de Software")
    assert_equal "EN", public_profile_language("OntoMI: An ontology grounded in the theory of multiple intelligences")
    assert_nil public_profile_language("OntoMI")
    assert_equal "Prêmios", public_profile_tab_name("Prêmios e reconhecimentos")
    assert_equal "Formação acadêmica", public_profile_tab_name("Formação acadêmica")
  end

  test "authors keep their order, skip declined ones and bold the profile owner" do
    owner = User.new(id: 42, name: "Jefferson Rodrigo Speck")
    project = ResearchProject.new
    project.research_contributors.build(name: "Hungaro, Alex Sandro", position: 0, status: :accepted)
    project.research_contributors.build(name: "Recusou Convite", position: 1, status: :declined)
    project.research_contributors.build(name: "Speck, Jefferson Rodrigo", position: 2, status: :accepted)
    project.research_contributors.build(name: "Marcolino, Anderson Silva", position: 3, status: :pending)

    html = public_profile_authors(project, owner)

    assert_equal "Hungaro, Alex Sandro; <strong>Speck, Jefferson Rodrigo</strong>; Marcolino, Anderson Silva", html
    assert_nil public_profile_authors(ResearchProject.new, owner)
  end
end
