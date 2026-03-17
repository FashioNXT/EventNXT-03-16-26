class GuestsController < ApplicationController
  before_action :set_event

  def import_spreadsheet
    if params[:file].present?
      # Logic to parse spreadsheet and create guests
      redirect_to event_path(@event), notice: 'Spreadsheet uploaded and guests are being parsed.'
    else
      redirect_to event_path(@event), alert: 'No file selected.'
    end
  end

  def create
    @guest = @event.guests.build(guest_params)
    @guest.save
    redirect_to event_path(@event)
  end

  private
  def set_event
    @event = Event.find(params[:event_id])
  end

  def guest_params
    params.require(:guest).permit(:first_name, :last_name, :email, :affiliation, :category)
  end
end
