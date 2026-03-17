# app/controllers/events_controller.rb
class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_box_office]

  def index
    @events = Event.all
  end

  def show
    @guests = @event.guests
    @seats = @event.seats
    
    # --- BOX OFFICE PAGINATION LOGIC ---
    @per_page = 20
    @current_page = (params[:page] || 1).to_i
    all_ticket_sales = @event.ticket_sales.order(created_at: :desc)
    
    @total_sales_count = all_ticket_sales.count
    # FIXED: Added .to_i and a fallback of 1 to prevent NilClass/Zero errors in the view
    @total_pages = [(@total_sales_count / @per_page.to_f).ceil, 1].max
    
    @ticket_sales = all_ticket_sales.offset((@current_page - 1) * @per_page).limit(@per_page)
    # ------------------------------------

    # Seating Summary Logic
    @seating_summary = @event.seats.group(:section, :category).sum(:total_count).map do |(s, c), total| 
      assigned = @event.guests.where(section: s, category: c).sum(:alloted_seats)
      { 
        section: s, 
        category: c, 
        total_seats: total, 
        seats_assigned: assigned 
      } 
    end

    # FIXED: Populating templates from DB so the GO buttons work in Guest & Referral tables
    @action_options = EmailTemplate.all.pluck(:name, :id)
  end

  def import_box_office
    if params[:file].present?
      begin
        spreadsheet = Roo::Spreadsheet.open(params[:file].path, extension: :xlsx)
        sheet = spreadsheet.sheet(0)
        header_row_index = (1..10).find { |i| sheet.row(i).map(&:to_s).join(' ').downcase.include?('email') }

        if header_row_index
          headers = sheet.row(header_row_index).map(&:to_s).map(&:strip).map(&:downcase)
          fn_idx = headers.index { |h| h.include?('first name') || h == 'first' }
          ln_idx = headers.index { |h| h.include?('last name') || h == 'last' }
          e_idx = headers.index { |h| h.include?('email') }
          c_idx = headers.index { |h| h.include?('category') || h.include?('type') }
          q_idx = headers.index { |h| h.include?('qty') || h.include?('number') }
          r_idx = headers.index { |h| h.include?('total') || h.include?('revenue') }

          ((header_row_index + 1)..sheet.last_row).each do |i|
            row = sheet.row(i)
            next if row[e_idx].blank?

            email = row[e_idx].to_s.strip
            fname = fn_idx ? row[fn_idx].to_s.strip : ""
            lname = ln_idx ? row[ln_idx].to_s.strip : ""
            qty   = row[q_idx].to_i
            rev   = row[r_idx].to_s.gsub(/[^\d\.]/, '').to_f

            @event.ticket_sales.create!(
              email: email, 
              first_name: fname, 
              last_name: lname, 
              category: row[c_idx].to_s.strip, 
              quantity: qty, 
              revenue: rev, 
              purchase_date: Time.current
            )
            
            guest = @event.guests.find_or_initialize_by(email: email)
            guest.update!(
              first_name: fname, 
              last_name: lname, 
              is_referrer: true, 
              tickets_purchased: (guest.tickets_purchased.to_i + qty), 
              total_amount: (guest.total_amount.to_f + rev)
            )
          end
          redirect_to event_path(@event), notice: "Portal Synced and Index Restored."
        end
      rescue => e
        redirect_to event_path(@event), alert: "Error: #{e.message}"
      end
    end
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end