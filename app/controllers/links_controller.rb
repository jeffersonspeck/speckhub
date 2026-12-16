class LinksController < ApplicationController
  skip_before_action :authenticate_user!, only: :redirect
  before_action :set_company, only: %i[index new create]
  before_action :set_link, only: %i[show edit update destroy qrcode]
  before_action :check_user_link_limit, only: %i[new create]

  def index
    authorize! :list, Link.new(company: @company)
    @links = @company.links.order(created_at: :desc).page(params[:page]).per(10)

    return unless request.format.pdf?

    rows = @links.map { |link| [link.original_url, link.short_url, link.access_count.to_s] }
    export_grid_pdf(
      title: t("app.navigation.links_qr"),
      headers: [Link.human_attribute_name(:original_url), Link.human_attribute_name(:short_url), t("app.links.counter")],
      rows: rows,
      filename: "links",
      company: @company
    )
  end

  def show
    authorize! :view, @link
  end

  def qrcode
    authorize! :qrcode, @link
    svg = @link.qr_code_svg

    render inline: <<~HTML, layout: false
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="utf-8">
        <title>QR Code</title>
        <style>
          body { text-align: center; padding: 50px; font-family: sans-serif }
          svg { margin-top: 20px }
        </style>
      </head>
      <body>#{svg}</body>
      </html>
    HTML
  end

  def redirect
    link = Link.find_by(token: params[:token])
    if link
      link.increment!(:access_count)
      redirect_to link.original_url, allow_other_host: true
    else
      render plain: t("app.flashes.link_not_found"), status: :not_found
    end
  end

  def new
    @link = @company.links.build(creator: current_user)
    authorize! :create, @link
  end

  def edit
    authorize! :update, @link
  end

  def create
    @link = @company.links.build(link_params)
    @link.creator = current_user
    authorize! :create, @link

    if @link.save
      redirect_to @link, notice: t("notices.created", model: @link)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize! :update, @link

    if @link.update(link_params)
      redirect_to @link, notice: t("notices.updated", model: @link)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize! :destroy, @link
    @link.destroy!
    redirect_to links_url, notice: t("notices.destroyed", model: @link)
  end

  private

  def set_company
    require_selected_company!
  end

  def set_link
    @link = Link.where(company_id: institutional_companies.select(:id)).find_by(id: params[:id])
    establish_company_context!(@link.company) if @link
    return if @link

    redirect_to links_path, alert: t("app.flashes.link_not_found_for_company")
  end

  def check_user_link_limit
    return unless @company && current_user.user? && @company.links.count >= 15

    redirect_to links_path, alert: t("app.flashes.link_limit", count: 15)
  end

  def link_params
    params.require(:link).permit(:original_url, :use_redirect)
  end
end
