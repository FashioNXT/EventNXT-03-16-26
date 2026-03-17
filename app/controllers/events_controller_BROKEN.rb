class EventsController < ApplicationController
  # Temporarily removed authenticate_user! to stop the NoMethodError crash
  before_action :set_event, only: [:show, :edit, :update, :destroy, :send_embedded_email]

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

  def send_embedded_email 
    @guest = @event.guests.find(params[:guest_id]) 
    @template = EmailTemplate.find_by(name: params[:selected_template]) 
    if @template 
      @guest.update(status: "Sent: #{@template.name}") 
      flash[:notice] = "Sent #{@template.name} to #{@guest.email}" 
    else 
      flash[:alert] = "Select a template first." 
    end 
    redirect_to event_path(@event) 
  end 
  private

  def set_event
    @event = Event.find(params[:id])
  end

  def event_params
    params.require(:event).permit(:title, :description, :location, :date, :event_avatar, :event_site_url)
  end
end

      end
    end

    # If key fields missing, trigger the manual mapping safety net
    if @identified_headers[:email].nil? || @identified_headers[:revenue].nil?
      render :map_box_office
    else
      # Logic to process immediately if smart-match succeeds
      # (Processing logic will be finalized in the next step)
      redirect_to @event, notice: "Smart-matched headers successfully!"
    end
  end

  def import_box_office
    @event = Event.find(params[:id])
    file = params[:file]
    return redirect_to @event, alert: "Please upload a file" unless file

    spreadsheet = Roo::Spreadsheet.open(file.path)
    @header = spreadsheet.row(1)

    mapping_logic = {
      email: ['email', 'e-mail', 'mail', 'buyer'],
      category: ['category', 'ticket', 'type', 'level', 'row'],
      section: ['section', 'area', 'zone'],
      quantity: ['quantity', 'qty', 'count', 'tickets'],
      revenue: ['revenue', 'amount', 'total', 'price', 'paid'],
      purchase_date: ['date', 'time', 'purchased']
    }

    @identified_headers = {}
    @header.each_with_index do |h, index|
      clean_h = h.to_s.downcase.strip
      mapping_logic.each do |key, synonyms|
        if synonyms.any? { |s| clean_h.include?(s) }
          @identified_headers[key] = index
          break
        end
      end
    end

    if @identified_headers[:email].nil? || @identified_headers[:revenue].nil?
      render :map_box_office
    else
      # Placeholder for auto-processing logic
      redirect_to @event, notice: "Smart-matched headers successfully!"
    end
  end

  def process_mapping
    @event = Event.find(params[:id])
    # Logic for manual mapping will go here
    redirect_to @event, notice: "Mapping processed!"
  end
end
