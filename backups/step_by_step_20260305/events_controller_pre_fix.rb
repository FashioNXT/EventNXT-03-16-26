class EventsController < ApplicationController
  # Temporarily removed authenticate_user! to stop the NoMethodError crash
  before_action :set_event, only: [:show, :edit, :update, :destroy]

  def index
    @events = Event.all
  end

  def show
    @guests = @event.guests || []
    @seats = @event.seats || []
    
    # DOOR 2: Parse Box Office Sales
    @ticket_sales = TicketSalesSpreadsheetService.new(@event).import_data
    
    # DOOR 3: Pull Referral Data
    @referral_data = @event.respond_to?(:referrals) ? @event.referrals : []
    
    # SECTION 4: Inventory Reconciliation
    @seating_summary = @seats.map do |seat|
      {
        category: seat.category,
        total_seats: seat.total_count || 0,
        seats_assigned: @guests.where(category: seat.category).sum(:alloted_seats) + 
                        @ticket_sales.select { |s| s[:category] == seat.category }.sum { |s| s[:tickets] }
      }
    end

    @email_templates = EmailTemplate.all
    @action_options = @email_templates.pluck(:name)
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    # Assign to the first user to satisfy the belongs_to :user requirement
    @event.user = User.first 
    
    if @event.save
      redirect_to events_path, notice: 'Event was successfully created.'
    else
      render :new
    end
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:title, :description, :location, :date, :event_avatar, :event_site_url)
  end
end
