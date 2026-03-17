class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy]

  def index
    @events = Event.all
  end

  def show
    @guests = @event.guests
    @seats = @event.seats
    @email_templates = EmailTemplate.all rescue []
    @ticket_sales = @event.ticket_sales
    @referral_data = @event.referral_data
    @action_options = ['Template 1', 'Template 2', 'Template 3', 'Template 4', 'Template 5', 'Template 6']
  end

  def create
    @event = current_user.events.build(event_params)
    if @event.save
      redirect_to @event, notice: 'Event was successfully created.'
    else
      render :new
    end
  end

  private
  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    # Removed box_office_date to fix the Routing Error/POST failure
    params.require(:event).permit(:title, :address, :description, :datetime, :event_site_url)
  end
end
