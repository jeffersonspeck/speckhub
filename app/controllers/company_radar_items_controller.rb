# The radar of an institution. Same screens as the personal one, under the permissions of
# the "radar" routine of each institutional role.
class CompanyRadarItemsController < RadarItemsController
  skip_before_action :ensure_personal_area!
  before_action :authorize_radar!

  private

  def set_company
    require_selected_company!
  end

  def authorize_radar!
    action = { "index" => :list, "show" => :view, "new" => :create, "edit" => :update }.fetch(action_name, action_name.to_sym)
    authorize! action, RadarItem.new(company: @company)
  end

  def radar_items
    @company.radar_items
  end

  def build_radar_item(attributes = {})
    @company.radar_items.new(attributes.merge(user: current_user))
  end

  def set_visible_radar_item
    @radar_item = radar_items.find(params[:id])
  end

  def load_institution_items; end

  def index_path
    company_radar_items_path(@company)
  end
end
