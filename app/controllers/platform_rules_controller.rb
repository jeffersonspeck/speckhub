class PlatformRulesController < ApplicationController
  before_action :ensure_platform_administrator!
  before_action :set_platform_rule, only: %i[edit update toggle]

  def index
    authorize! :read, PlatformRule
    PlatformRule.ensure_defaults!
    @platform_rules = PlatformRule.ordered
  end

  def edit
    authorize! :update, @platform_rule
  end

  def update
    authorize! :update, @platform_rule
    @platform_rule.updated_by = current_user

    if @platform_rule.update(platform_rule_params)
      redirect_to platform_rules_path, notice: t("app.flashes.rule_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def toggle
    authorize! :update, @platform_rule
    @platform_rule.update!(active: !@platform_rule.active?, updated_by: current_user)
    redirect_to platform_rules_path, notice: @platform_rule.active? ? t("app.flashes.rule_activated") : t("app.flashes.rule_deactivated")
  end

  private

  def ensure_platform_administrator!
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master?
  end

  def set_platform_rule
    @platform_rule = PlatformRule.find(params[:id])
  end

  def platform_rule_params
    permitted = params.require(:platform_rule).permit(:value, :active)
    if @platform_rule.boolean?
      permitted[:value] = ActiveModel::Type::Boolean.new.cast(permitted[:value]).to_s
    end
    permitted
  end
end
