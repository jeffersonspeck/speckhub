require "test_helper"

class DiscussionsControllerTest < ActionDispatch::IntegrationTest
  test "anonymous discussion hides the author from users and reveals it to admin and master" do
    discussion = Discussion.create!(user: users(:member), title: "Tema sensível", body: "Texto da discussão", anonymous: true)

    sign_in users(:two)
    get discussion_url(discussion)
    assert_includes response.body, I18n.t("community.anonymous")
    assert_not_includes response.body, users(:member).name

    sign_out users(:two)
    sign_in users(:admin)
    get discussion_url(discussion)
    assert_includes response.body, users(:member).name

    sign_out users(:admin)
    sign_in users(:master)
    get discussion_url(discussion)
    assert_includes response.body, users(:member).name
  end

  test "the author's name opens a public profile in a new tab and anonymous authors get no link" do
    users(:member).create_journey_profile!(slug: "autor-da-discussao", public: true)
    signed = Discussion.create!(user: users(:member), title: "Tema aberto", body: "Texto")
    hidden = Discussion.create!(user: users(:member), title: "Tema anônimo", body: "Texto", anonymous: true)
    sign_in users(:two)

    get discussion_url(signed)
    assert_select "a[data-author-profile][href=?][target=_blank]", public_profile_path("autor-da-discussao"), text: users(:member).name
    assert_select ".community-author .community-avatar"

    get discussion_url(hidden)
    assert_select "a[data-author-profile]", count: 0

    get discussions_url
    assert_select "a[data-author-profile][href=?]", public_profile_path("autor-da-discussao"), count: 1
  end

  test "authors without a public profile show only the name" do
    discussion = Discussion.create!(user: users(:member), title: "Sem perfil", body: "Texto")
    sign_in users(:two)

    get discussion_url(discussion)
    assert_select "a[data-author-profile]", count: 0
    assert_select ".community-author-name", text: users(:member).name
  end

  test "user creates a discussion with an attachment" do
    sign_in users(:member)
    upload = fixture_file_upload(Rails.root.join("test.jpg"), "image/jpeg")

    assert_difference("Discussion.count") do
      post discussions_url, params: { discussion: { title: "Com anexo", body: "Descrição", attachments: [upload] } }
    end

    assert_predicate Discussion.order(:created_at).last.attachments, :attached?
  end

  test "comments can be anonymous nested and attached" do
    discussion = Discussion.create!(user: users(:one), title: "Pergunta", body: "Conteúdo")
    sign_in users(:member)
    post discussion_discussion_comments_url(discussion), params: {
      discussion_comment: { body: "Resposta principal", anonymous: true }
    }
    parent = DiscussionComment.order(:created_at).last
    upload = fixture_file_upload(Rails.root.join("test.jpg"), "image/jpeg")

    post discussion_discussion_comments_url(discussion), params: {
      discussion_comment: { body: "Resposta encadeada", parent_id: parent.id, anonymous: true, attachments: [upload] }
    }
    reply = DiscussionComment.order(:created_at).last

    assert_equal parent, reply.parent
    assert_predicate reply.attachments, :attached?
    assert_equal 2, discussion.reload.comments_count

    sign_out users(:member)
    sign_in users(:two)
    get discussion_url(discussion)
    assert_includes response.body, I18n.t("community.anonymous")
    assert_not_includes response.body, users(:member).name

    sign_out users(:two)
    sign_in users(:admin)
    get discussion_url(discussion)
    assert_includes response.body, users(:member).name
  end

  test "master cannot publish discussions or comments" do
    discussion = Discussion.create!(user: users(:member), title: "Aberta", body: "Texto")
    sign_in users(:master)

    assert_no_difference("Discussion.count") do
      post discussions_url, params: { discussion: { title: "Master", body: "Não deve publicar" } }
    end
    assert_no_difference("DiscussionComment.count") do
      post discussion_discussion_comments_url(discussion), params: { discussion_comment: { body: "Comentário" } }
    end
  end

  test "regular user cannot force an administrative status" do
    sign_in users(:member)

    post discussions_url, params: {
      discussion: { title: "Discuss?o comum", body: "Conte?do", status: "hidden" }
    }

    discussion = Discussion.order(:created_at).last
    assert_predicate discussion, :open?
    assert_redirected_to discussion_url(discussion)
  end

  test "index renders a safe formatted excerpt and the standard forum controls" do
    discussion = Discussion.create!(
      user: users(:member),
      title: "Prévia formatada do fórum",
      body: "<p>Começo com <strong>destaque</strong><script>alert('xss')</script></p>"
    )
    sign_in users(:member)

    get discussions_url

    assert_response :success
    assert_select "a.btn.btn-primary[href='#{new_discussion_path}']"
    assert_select "form[action='#{discussions_path}'][method='get']" do
      assert_select "input[name='q']"
      assert_select "select[name='scope']"
      assert_select "select[name='status']"
      assert_select "input[name='date_from'][type='date']"
      assert_select "input[name='date_to'][type='date']"
      assert_select "select[name='sort']"
    end
    assert_select "##{ActionView::RecordIdentifier.dom_id(discussion)} .forum-discussion-excerpt.journey-clamp strong", text: "destaque"
    assert_select "##{ActionView::RecordIdentifier.dom_id(discussion)} .forum-discussion-excerpt script", count: 0
  end

  test "index can show only the signed in user's discussions" do
    own_discussion = Discussion.create!(user: users(:member), title: "Tópico exclusivo do autor", body: "Conteúdo próprio")
    other_discussion = Discussion.create!(user: users(:two), title: "Tópico exclusivo de outra pessoa", body: "Conteúdo alheio")
    sign_in users(:member)

    get discussions_url, params: { scope: "mine" }

    assert_response :success
    assert_includes response.body, own_discussion.title
    assert_not_includes response.body, other_discussion.title
  end

  test "index filters by publication period and status without failing on invalid dates" do
    old_discussion = Discussion.create!(user: users(:member), title: "Tópico antigo para período", body: "Antigo")
    old_discussion.update_columns(created_at: 2.months.ago, updated_at: 2.months.ago)
    recent_discussion = Discussion.create!(user: users(:member), title: "Tópico recente para período", body: "Recente")
    closed_discussion = Discussion.create!(user: users(:member), title: "Tópico encerrado para filtro", body: "Encerrado", status: :closed)
    sign_in users(:member)

    get discussions_url, params: { date_from: 7.days.ago.to_date.iso8601 }

    assert_response :success
    assert_includes response.body, recent_discussion.title
    assert_not_includes response.body, old_discussion.title

    get discussions_url, params: { status: "closed" }

    assert_response :success
    assert_includes response.body, closed_discussion.title
    assert_not_includes response.body, recent_discussion.title

    get discussions_url, params: { date_from: "data-inválida", date_to: "também-inválida" }
    assert_response :success
  end

  test "index searches title and formatted body and supports forum ordering" do
    most_commented = Discussion.create!(
      user: users(:member),
      title: "Ordenação fórum com mais respostas",
      body: "<p>TermoLocalizavel no conteúdo</p>"
    )
    most_commented.update_columns(comments_count: 12, created_at: 1.day.ago)
    oldest = Discussion.create!(
      user: users(:member),
      title: "Ordenação fórum mais antiga",
      body: "<p>Outro texto</p>"
    )
    oldest.update_columns(comments_count: 2, created_at: 1.month.ago)
    sign_in users(:member)

    get discussions_url, params: { q: "TermoLocalizavel" }
    assert_response :success
    assert_includes response.body, most_commented.title
    assert_not_includes response.body, oldest.title

    get discussions_url, params: { q: "Ordenação fórum", sort: "most_commented" }
    cards = css_select(".forum-discussion-card")
    assert_equal ActionView::RecordIdentifier.dom_id(most_commented), cards.first["id"]

    get discussions_url, params: { q: "Ordenação fórum", sort: "oldest" }
    cards = css_select(".forum-discussion-card")
    assert_equal ActionView::RecordIdentifier.dom_id(oldest), cards.first["id"]
  end

  test "editing a discussion keeps its attachments unless marked for removal" do
    user = users(:member)
    discussion = user.discussions.create!(title: "Com anexo", body: "Texto")
    discussion.attachments.attach(io: StringIO.new("a"), filename: "a.txt")
    sign_in user

    patch discussion_url(discussion), params: { discussion: { title: "Editada", attachments: [""] } }
    assert_redirected_to discussion_url(discussion)
    assert_equal 1, Discussion.find(discussion.id).attachments.count

    patch discussion_url(discussion), params: { discussion: { title: "Editada", attachments: [""], remove_attachments: [discussion.attachments.first.id] } }
    assert_equal 0, Discussion.find(discussion.id).attachments.count
  end
end
