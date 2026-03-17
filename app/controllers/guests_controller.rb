class GuestsController < ApplicationController
  before_action :set_event

  def new
    @guest = @event.guests.build
  end

  def edit
    @guest = @event.guests.find(params[:id])
  end

  # ... other actions ...

  private

  def set_event
    @event = Event.find(params[:event_id])
  end
end
