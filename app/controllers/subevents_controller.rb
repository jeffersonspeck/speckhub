class SubeventsController < ApplicationController
  before_action :set_event
  before_action :set_subevent

  def destroy
    @event_event = EventEvent.find_by(sub_event_id: @subevent.id)
    begin
      @event_event.delete
    rescue 
    
    end
    begin
      @subevent.delete
      render json: { success: true }      
    rescue
      render json: { success: false, error: @subevent.errors.full_messages.join(", ") }, status: :unprocessable_entity
    end
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_subevent
    @subevent = @event.subevents.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html { redirect_to company_event_path(@event.company, @event), alert: "Subevento não encontrado." }
      format.json { render json: { success: false, error: "Subevento não encontrado." }, status: :not_found }
    end
  end
end