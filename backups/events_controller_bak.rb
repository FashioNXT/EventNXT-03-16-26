class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy]

  def index
    @events = Event.all
  end

  def show
    @errors = nil
    @email_templates = EmailTemplate.all
    # Load spreadsheet data using the Service
    @ticket_sales = @event.event_box_office.present? ? TicketSalesSpreadsheetService.new(@event).import_data : []
    
    # Pass @ticket_sales into your existing summary methods
    summary_data = @event.calculate_seating_summary(@ticket_sales)
    @seats = summary_data
    @seating_summary = summary_data
    @guests = @event.guests
    @referral_data = @event.update_referral_data(@ticket_sales)
  end

  def new
    @event = Event.new
    render :new, locals: { event: @event }
  end

  def create
    @event = Event.new(event_params)
    @event.user = @@current_user
    if @event.save
      redirect_to events_path, notice: "Event created."
    else
      render :new, status: :unprocessable_entity, locals: { event: @event }
    end
  end

  def edit
    render :edit, locals: { event: @event }
  end

  def update
    if @event.update(event_params)
      if params[:event][:event_box_office].present?
        @event.process_box_office_file(params[:event][:event_box_office].path)
        notice_msg = "Event updated and Box Office file processed."
      else
        notice_msg = "Event updated."
      end
      redirect_to event_path(@event), notice: notice_msg
    else
      render :edit, status: :unprocessable_entity, locals: { event: @event }
    end
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:title, :ticket_url, :description, :address, :datetime, :ticket_source, :event_avatar, :event_box_office)
  end
end
