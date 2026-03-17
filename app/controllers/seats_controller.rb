class SeatsController < ApplicationController
  before_action :set_event

  def create
    @seat = @event.seats.build(seat_params)
    if @seat.save
      redirect_to event_path(@event), notice: "Seat category added."
    else
      redirect_to event_path(@event), alert: "Error: " + @seat.errors.full_messages.join(", ")
    end
  end

  def update
    @seat = @event.seats.find(params[:id])
    if @seat.update(seat_params)
      redirect_to event_path(@event), notice: "Seat updated."
    else
      redirect_to event_path(@event), alert: "Update failed."
    end
  end

  def destroy
    @seat = @event.seats.find(params[:id])
    @seat.destroy
    redirect_to event_path(@event), notice: "Seat removed."
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def seat_params
    params.require(:seat).permit(:category, :section, :total_count)
  end
end
