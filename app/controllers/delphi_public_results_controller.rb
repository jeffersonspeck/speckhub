class DelphiPublicResultsController < ApplicationController
  skip_before_action :authenticate_user!, only: :show
  before_action :set_delphi_study

  def show
    return render "delphi_public_results/not_public", status: :not_found unless @delphi_study&.results_public?

    @research_project = @delphi_study.research_project
    @closed_rounds = @delphi_study.closed_rounds.includes(delphi_statements: { delphi_responses: :delphi_participant })
  end

  private

  def set_delphi_study
    @delphi_study = DelphiStudy.find_by(public_token: params[:token])
    render "delphi_public_results/not_public", status: :not_found if @delphi_study.blank?
  end
end
