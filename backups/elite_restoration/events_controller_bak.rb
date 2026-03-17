class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :send_embedded_email]

  def index
    @events = Event.all || []
  end

  def show
    @guests = @event.guests || []
    @seats = @event.respond_to?(:seats) ? @event.seats : []
    @ticket_sales = []
    @seating_summary = @guests.map { |g| { category: 'General', section: 'Main', total_seats: g.alloted_seats || 0, seats_assigned: g.commited_seats || 0 } }
    
    @email_templates = EmailTemplate.all
    @action_options = @email_templates.pluck(:name)
    @referral_data = []
  end

  def send_embedded_email
    template = EmailTemplate.find_by(name: params[:email_template])
    if template
      flash[:notice] = "SUCCESS: '#{template.name}' has been active for #{@event.guests.count} guests."
    else
      flash[:alert] = "ERROR: Please select a template."
    end
    redirect_to event_path(@event)
  end

  private
  def set_event
    @event = Event.find(params[:id])
  end
end
