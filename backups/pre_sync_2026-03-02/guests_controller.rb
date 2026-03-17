class GuestsController < ApplicationController
  before_action :require_event, except: [:book_seats, :update_commited_seats]
  before_action :set_guest, only: [:show, :edit, :update, :destroy]
  skip_before_action :check_portal_session, only: [:book_seats, :update_commited_seats]

  def index
    @guests = @event.guests
  end

  def new
    @guest = @event.guests.build
  end

  def create
    @guest = @event.guests.build(guest_params)
    if Guest.exists?(email: @guest.email, event_id: @event.id)
      redirect_to event_path(@event), alert: "Guest already exists."
    elsif @guest.save
      redirect_to event_path(@event), notice: "Guest created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @guest.update(guest_params)
      redirect_to event_path(@event), notice: "Guest updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @guest.destroy
    redirect_to event_path(@event), notice: "Guest deleted."
  end

  def import_spreadsheet
    if params[:file].present?
      result = Guest.import_spreadsheet(params[:file], params[:event_id])
      redirect_to event_path(params[:event_id]), notice: result[:message]
    else
      redirect_to event_path(params[:event_id]), alert: "No file selected."
    end
  end

  private

  def require_event
    @event = @current_user.events.find(params[:event_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to events_path, alert: "Access Denied."
  end

  def set_guest
    @guest = @event.guests.find(params[:id])
  end

  def guest_params
    params.require(:guest).permit(:first_name, :last_name, :email, :affiliation, :category, :section, :alloted_seats, :commited_seats, :status, :event_id)
  end
end
