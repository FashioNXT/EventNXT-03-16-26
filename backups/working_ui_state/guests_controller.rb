class GuestsController < ApplicationController
  before_action :set_event

  def index
    @guests = @event.guests
  end

  def new
    @guest = @event.guests.build
  end

  def edit
    @guest = @event.guests.find(params[:id])
  end

  def create
    @guest = @event.guests.build(guest_params)
    if @guest.save
      redirect_to event_path(@event), notice: 'Guest added successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @guest = @event.guests.find(params[:id])
    if @guest.update(guest_params)
      redirect_to event_path(@event), notice: 'Guest updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def guest_params
    params.require(:guest).permit(
      :first_name, :last_name, :email, :status, 
      :affiliation, :category, :section, 
      :alloted_seats, :commited_seats
    )
  end
end
