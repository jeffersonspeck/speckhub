# Keeps the last filters a person used on a list in a signed cookie, so the list opens
# already filtered the next time. The cookie is tied to the signed-in user.
module RememberedFilters
  extend ActiveSupport::Concern

  COOKIE_LIFETIME = 1.year

  private

  # Call from an index action. Returns true when it redirected to the remembered filters.
  #   - `?clear=1` forgets them and shows the list without filters;
  #   - a request carrying any filter key (a submitted form or a status button) saves them;
  #   - a bare visit redirects to the saved filters, if any.
  def apply_remembered_filters(name, keys)
    cookie = :"#{name}_filters"
    keys = keys.map(&:to_s)

    if params[:clear].present?
      cookies.delete(cookie)
      return false
    end

    if keys.any? { |key| params.key?(key) }
      chosen = params.permit(*keys).to_h.compact_blank
      if chosen.empty?
        cookies.delete(cookie)
      else
        cookies.signed[cookie] = { value: { "user_id" => current_user.id, "filters" => chosen }.to_json, expires: COOKIE_LIFETIME.from_now, httponly: true, same_site: :lax }
      end
      return false
    end

    saved = remembered_filters(cookie, keys)
    return false if saved.blank?

    redirect_to url_for(saved.merge(only_path: true))
    true
  end

  def remembered_filters(cookie, keys)
    data = JSON.parse(cookies.signed[cookie].to_s)
    return {} unless data.is_a?(Hash) && data["user_id"] == current_user.id && data["filters"].is_a?(Hash)

    data["filters"].slice(*keys).transform_values(&:to_s).compact_blank
  rescue JSON::ParserError
    {}
  end
end
