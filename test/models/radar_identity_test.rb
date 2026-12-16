require "test_helper"

class RadarIdentityTest < ActiveSupport::TestCase
  def create(owner = users(:member), **attributes)
    owner.radar_items.create!({ name: "Evento" }.merge(attributes))
  end

  def same?(first, second) = first.reload.identity_key == second.reload.identity_key

  test "ties items of the same year, acronym and address, across users and institutions" do
    first = create(acronym: "SBIE", year: 2027, url: "https://www.sbie.org.br/2027/")
    second = create(users(:two), acronym: "sbie 2027", starts_on: Date.new(2027, 10, 1), url: "http://sbie.org.br/2027")
    institutional = companies(:one).radar_items.create!(name: "SBIE 2027", acronym: "SBIE")

    assert same?(first, second)
    assert same?(first, institutional)
  end

  test "keeps apart other years, conflicting addresses, other kinds and events without a year" do
    first = create(acronym: "SBIE", year: 2027, url: "https://sbie.org.br")

    refute same?(first, create(acronym: "SBIE", year: 2028, url: "https://sbie.org.br"))
    refute same?(first, create(acronym: "SBIE", year: 2027, url: "https://outro.org"))
    refute same?(first, create(acronym: "EDUCOMP", year: 2027, url: "https://sbie.org.br"))
    refute same?(first, create(kind: :journal, acronym: "SBIE", year: 2027))
    refute same?(create(acronym: "CBIE"), create(acronym: "CBIE"))
    refute same?(create(year: 2027), create(year: 2027))
  end

  test "journals are recognized without a year" do
    assert same?(create(kind: :journal, acronym: "RBIE"), create(kind: :journal, acronym: "RBIE"))
  end

  test "identity follows relevant edits only" do
    first = create(acronym: "SBIE", year: 2027)
    second = create(acronym: "SBEI", year: 2027)
    key = second.identity_key
    second.update!(notes: "x")
    assert_equal key, second.identity_key

    second.update!(acronym: "SBIE")
    assert same?(first, second)
    second.update!(year: 2028)
    refute same?(first, second)
  end

  test "calls are matched by acronym or name within the same event" do
    mine = create(name: "CSBC", acronym: "CSBC", year: 2027, url: "https://csbc.sbc.org.br")
    theirs = create(users(:two), name: "CSBC 2027", acronym: "CSBC", year: 2027)
    wei = create(name: "WEI", parent: mine, url: "https://csbc.sbc.org.br")
    semish = create(name: "SEMISH", parent: mine, url: "https://csbc.sbc.org.br")

    assert same?(wei, create(users(:two), name: "wei", parent: theirs))
    refute same?(wei, semish)
    refute same?(wei, mine)
    refute same?(wei, create(users(:two), name: "WEI", parent: create(users(:two), acronym: "CBIE", year: 2027)))
  end

  test "special issues of different journals are kept apart" do
    first = create(kind: :journal, acronym: "RBIE")
    second = create(users(:two), kind: :journal, acronym: "RENOTE")
    refute same?(create(name: "Dossiê IA", parent: first), create(users(:two), name: "Dossiê IA", parent: second))
  end

  test "calls are recognized once their events are" do
    mine = create(acronym: "CSBC", year: 2027)
    theirs = create(users(:two), acronym: "CSBD", year: 2027)
    first = create(name: "WEI", parent: mine)
    second = create(users(:two), name: "WEI", parent: theirs)
    refute same?(first, second)

    theirs.update!(acronym: "CSBC")
    assert same?(mine, theirs)
    assert same?(first, second)
  end
end
