class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_box_office, :send_embedded_email]

  def index
    @events = Event.all
  end

  def show
    @guests = @event.guests
    @seats = @event.seats
    
    # --- SEATING SUMMARY ---
    @seating_summary = @event.seats.order(:section).map do |seat|
      s, c, total = seat.section, seat.category, seat.total_count
      allotted = @event.guests.where(section: s, category: c).sum(:alloted_seats)
      committed = @event.guests.where(section: s, category: c).sum(:commited_seats)
      sold = @event.ticket_sales.where(category: c).sum(:quantity)
      { 
        section: s, category: c, total_seats: total, 
        allotted: allotted, committed: committed, sold: sold,
        remaining: total - (committed + sold),
        est_remaining: total - (allotted + sold)
      } 
    end

    # --- REFERRAL REWARDS (NESTED FOR 8-COLUMN STACKED VIEW) ---
    @referral_rewards = @event.guests.where(is_referrer: true).map do |referrer|
      # Get all guests referred by this specific ID
      referred_guests = @event.guests.where(referred_by_id: referrer.id)
      
      friends_data = []
      total_qty = 0
      total_rev = 0.0

      referred_guests.each do |rg|
        # Match ticket sales by email
        attributed_sales = @event.ticket_sales.where(email: rg.email)
        
        # Strict first-touch: Only count sales AFTER the referral link was clicked
        if rg.clicked_referral_at.present?
          attributed_sales = attributed_sales.where("purchase_date > ?", rg.clicked_referral_at)
        end

        qty = attributed_sales.sum(:quantity)
        rev = attributed_sales.sum(:revenue).to_f
        
        total_qty += qty
        total_rev += rev

        # Build the individual row data for the "Referred Persons" and "Purchase Time" columns
        friends_data << {
          email: rg.email,
          clicked_at: rg.clicked_referral_at&.strftime("%b %d, %y %I:%M%p") || "No Click",
          tickets: qty,
          amount: rev
        }
      end

      {
        id: referrer.id,
        first_name: referrer.first_name,
        last_name: referrer.last_name,
        email: referrer.email,
        reward_input: referrer.reward_input || 0,
        reward_type: referrer.reward_type || 'percent',
        total_tickets: total_qty,
        total_amount: total_rev,
        friends: friends_data # Data for the nested table rows
      }
    end

    # --- BOX OFFICE PAGINATION ---
    @per_page = 20
    @current_page = (params[:page] || 1).to_i
    all_ticket_sales = @event.ticket_sales.order(created_at: :desc)
    @total_sales_count = all_ticket_sales.count
    @total_pages = [(@total_sales_count / @per_page.to_f).ceil, 1].max
    @ticket_sales = all_ticket_sales.offset((@current_page - 1) * @per_page).limit(@per_page)

    @action_options = EmailTemplate.all.pluck(:name, :id)
  end

  def import_box_office
    if params[:file].present?
      begin
        ext = File.extname(params[:file].path).downcase
        rows = []

        if ext == '.csv'
          require 'csv'
          CSV.foreach(params[:file].path, headers: true) do |row| 
            rows << row.to_h.transform_keys { |k| k.to_s.downcase.strip }
          end
        else
          spreadsheet = Roo::Spreadsheet.open(params[:file].path, extension: :xlsx)
          sheet = spreadsheet.sheet(0)
          header_row_idx = (1..10).find { |i| sheet.row(i).map(&:to_s).join(' ').downcase.include?('email') }
          if header_row_idx
            headers = sheet.row(header_row_idx).map(&:to_s).map(&:strip).map(&:downcase)
            ((header_row_idx + 1)..sheet.last_row).each { |i| rows << headers.zip(sheet.row(i)).to_h }
          end
        end

        rows.each do |row|
          email = (row['email'] || row.find { |k, v| k.to_s.include?('email') }&.last).to_s.strip
          next if email.blank?

          fname, lname = (row['first name'] || row['first'] || ""), (row['last name'] || row['last'] || "")
          cat = (row['category'] || row['type'] || "").to_s.strip
          qty = (row['qty'] || row['quantity'] || row['number'] || 0).to_i
          rev = (row['total'] || row['revenue'] || 0).to_s.gsub(/[^\d\.]/, '').to_f

          @event.ticket_sales.create!(
            email: email, first_name: fname.to_s.strip, last_name: lname.to_s.strip, 
            category: cat, quantity: qty, revenue: rev, 
            purchase_date: Time.current
          )
          
          guest = @event.guests.find_or_initialize_by(email: email)
          guest.update!(first_name: fname.to_s.strip, last_name: lname.to_s.strip, is_referrer: true)
        end
        redirect_to event_path(@event), notice: "Portal Synced Successfully."
      rescue => e
        redirect_to event_path(@event), alert: "Error: #{e.message}"
      end
    end
  end

  def send_embedded_email
    @event = Event.find(params[:id])
    guest = Guest.find(params[:guest_id])
    template = EmailTemplate.find(params[:template_id])
    GuestMailer.invitation_email(guest, template, @event).deliver_now
    guest.update(status: 'Invited')
    redirect_to event_path(@event), notice: "Invitation sent to #{guest.email}."
  end

  private
  def set_event; @event = Event.find(params[:id]); end
end