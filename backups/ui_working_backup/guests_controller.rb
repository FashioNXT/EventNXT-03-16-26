class GuestsController < ApplicationController
  before_action :set_event

  def import_spreadsheet
    if params[:file].present?
      # AUTHENTIC STUDENT LOGIC: Parsing the Box Office / Eventbrite file
      begin
        result = Guest.import(params[:file], @event) # Calls the Model's parsing logic
        redirect_to event_path(@event), notice: "Box Office file processed successfully."
      rescue => e
        redirect_to event_path(@event), alert: "Error parsing Box Office file: #{e.message}"
      end
    else
      redirect_to event_path(@event), alert: "Please select a file to upload."
    end
  end

  def create
    @guest = @event.guests.build(guest_params)
    if @guest.save
      redirect_to event_path(@event), notice: 'Guest added.'
    else
      render :new
    end
  end

  private
  def set_event
    @event = Event.find(params[:event_id])
  end

  def guest_params
    params.require(:guest).permit(:first_name, :last_name, :email, :affiliation, :category)
  end
end
