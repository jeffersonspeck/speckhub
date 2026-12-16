class CertificateElementsController < ApplicationController
  load_and_authorize_resource
  before_action :set_certificate_element, only: %i[show edit update destroy]

  # GET /certificate_elements
  def index
    @certificate_elements = CertificateElement.all.page(params[:page]).per(10)
  end

  # GET /certificate_elements/1
  def show
  end

  # GET /certificate_elements/new
  def new
    @certificate_element = CertificateElement.new
  end

  # GET /certificate_elements/1/edit
  def edit
  end

  # POST /certificate_elements
  def create
    @certificate_element = CertificateElement.new(certificate_element_params)

    if @certificate_element.save
      redirect_to @certificate_element, notice: t('notices.created', model: @CertificateElement)
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /certificate_elements/1
  def update
    if @certificate_element.update(certificate_element_params)
      redirect_to @certificate_element, notice: t('notices.updated', model: @CertificateElement)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /certificate_elements/1
  def destroy
    @certificate_element.destroy
    redirect_to certificate_elements_url, notice: t('notices.destroyed', model: @CertificateElement)
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_certificate_element
    @certificate_element = CertificateElement.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def certificate_element_params
    params.require(:certificate_element).permit!
  end
end
