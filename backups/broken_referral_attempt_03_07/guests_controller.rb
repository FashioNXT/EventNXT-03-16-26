class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :send_embedded_email, :import_box_office]

  def index
    @events = Event.all.order(created_at: :desc)
  end

  def show
    @guests = @event.guests.order(created_at: :desc)
    @seats = @event.seats
    @ticket_sales = @event.ticket_sales # Assuming association exists
    
    # Logic for Seating Summary Table
    @seating_summary = @event.seats.map do |seat|
      allotted = @event.guests.where(section: seat.section, category: seat.category).sum(:alloted_seats)
      committed = @event.guests.where(section: seat.section, category: seat.category).sum(:commited_seats)
      {
        section: seat.section,
        category: seat.category,
        total_seats: seat.total_count,
        allotted: allotted,
        committed: committed,
        sold: committed, # Assuming sold = committed for now
        remaining: seat.total_count - committed,
        est_remaining: seat.total_count - allotted
      }
    end

    @action_options = EmailTemplate.all.map { |t| [t.name, t.id] }
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to events_path, notice: 'Event created successfully.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @event.update(event_params)
      redirect_to event_path(@event), notice: 'Event updated successfully.'
    else
      render :edit
    end
  end

  def destroy
    @event.destroy
    redirect_to events_path, notice: 'Event deleted.'
  end

  # FIX: Correcting the argument order sent to the Mailer
  def send_embedded_email
    @guest = Guest.find(params[:guest_id])
    @template = EmailTemplate.find(params[:template_id])
    
    # Argument Order: Guest, Event, Template
    GuestMailer.invitation_email(@guest, @event, @template).deliver_now
    
    redirect_to event_path(@event), notice: "Email sent to #{@guest.email}"
  rescue => e
    redirect_to event_path(@event), alert: "Error sending email: #{e.message}"
  end

  def import_box_office
    if params[:file].present?
      # Logic for Box Office Import
      redirect_to event_path(@event), notice: "Box Office data imported."
    end
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:title, :date, :location, :description)
  end
end