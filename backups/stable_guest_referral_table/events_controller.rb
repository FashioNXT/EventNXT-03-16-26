class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy, :import_ticket_sales, :send_email, :confirm_send_email, :send_referral_to_friend]

  def index
    @events = Event.all
  end

  def show
    if params[:ref].present?
      referral = Referral.find_by(ref_code: params[:ref], event_id: @event.id)
      if referral
        referral.update(clicked_at: Time.current, status: "Clicked") unless referral.clicked_at.present?
        redirect_to "#{@event.event_box_office}?ref=#{params[:ref]}", allow_other_host: true and return
      end
    end

    @referrer_email = params[:referrer_email]
    if @referrer_email.present?
      @referrer = @event.guests.find_by(email: @referrer_email)
      @my_referrals = @event.referrals.where(referrer_email: @referrer_email)
    end

    @guests = @event.guests
    @seats = @event.seats
    @email_templates = EmailTemplate.where(name: ["Save the Date", "RSVP Invitation", "RSVP Reminder", "Information"]).order(:name)
    @seating_summary = @event.seats.map do |seat|
      {
        section: seat.section,
        category: seat.category,
        total_seats: seat.total_count,
        allotted: @event.guests.where(section: seat.section, category: seat.category).sum(:alloted_seats),
        committed: @event.guests.where(section: seat.section, category: seat.category).sum(:commited_seats),
        sold: TicketSale.where(event_id: @event.id, section: seat.section, category: seat.category).count
      }
    end
  end

  def new; @event = Event.new; end
  def edit; end

  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to @event, notice: "Event created successfully."
    else
      render :new
    end
  end

  def update
    if @event.update(event_params)
      redirect_to @event, notice: 'Event updated.'
    else
      render :edit
    end
  end

  def send_email
    @guest = Guest.find(params[:guest_id])
    @template = EmailTemplate.find(params[:template_id])
    
    rsvp_url = "#{request.base_url}/guests/book_seats?rsvp_link=#{@guest.rsvp_link}"
    ref_record = @event.referrals.find_by(guest_id: @guest.id)
    ref_code = ref_record ? ref_record.ref_code : "REF123"
    box_office_url = "#{@event.event_box_office}?ref=#{ref_code}"
    portal_url = "#{request.base_url}/events/#{@event.id}?referrer_email=#{@guest.email}"

    @rendered_body = @template.body.dup
    @rendered_body.gsub!("{{guest_name}}", "#{@guest.first_name} #{@guest.last_name}")
    @rendered_body.gsub!("{{event_name}}", @event.title || "")
    @rendered_body.gsub!("{{alloted_seats}}", @guest.alloted_seats.to_s)
    @rendered_body.gsub!("{{section}}", @guest.section || "")
    @rendered_body.gsub!("{{rsvp_link}}", rsvp_url)
    
    if @template.name.include?("Referral Reward") || @template.name.include?("Referred Person")
      @rendered_body.gsub!("{{referral_link}}", box_office_url)
    else
      @rendered_body.gsub!("{{referral_link}}", portal_url)
    end
  end

  def confirm_send_email
    @guest = Guest.find(params[:guest_id])
    @template = EmailTemplate.find(params[:template_id])
    EventMailer.with(
      recipient_email: @guest.email, 
      body: params[:rendered_body], 
      subject: @template.subject.gsub("{{event_name}}", @event.title || "")
    ).general_email.deliver_now
    redirect_to @event, notice: "Email sent!"
  end

  def send_referral_to_friend
    @referrer = Guest.find_by(email: params[:referrer_email], event_id: @event.id)
    @template = EmailTemplate.find_by(name: "Referred Person Invitation")
    unique_code = rand(100000..999999)
    
    Referral.create!(
      event_id: @event.id, 
      guest_id: @referrer.id,
      referrer_name: "#{@referrer.first_name} #{@referrer.last_name}",
      referrer_email: @referrer.email, 
      email: params[:friend_email],
      referred_friend_name: params[:friend_name], 
      ref_code: unique_code,
      status: "Sent",
      referred: "Pending"
    )
    
    EventMailer.with(
      recipient_email: params[:friend_email],
      friend_name: params[:friend_name],
      referrer: @referrer,
      event: @event,
      template: @template,
      ref_code: unique_code
    ).referred_person_email.deliver_now
    
    redirect_to event_path(@event, referrer_email: @referrer.email), notice: "Invitation sent!"
  end

  def import_ticket_sales
    file = params[:file]
    return redirect_to @event, alert: 'Upload a CSV' unless file.present?
    require 'csv'
    CSV.foreach(file.path, headers: true) do |row|
      email = (row['Email'] || row['Purchaser Email'])&.strip&.downcase
      next if email.blank?
      purchase_time = Time.parse(row['Timestamp'] || row['Date'] || Time.current.to_s)
      sale = TicketSale.create!(event_id: @event.id, email: email, amount: row['Amount'].to_f, quantity: row['Qty'].to_i, purchase_date: purchase_time)
      winner = @event.referrals.where(email: email).where("clicked_at <= ?", purchase_time).order(clicked_at: :asc).first
      if winner
        winner.tickets += sale.quantity
        winner.amount += sale.amount
        winner.status = "Converted"
        winner.save!
      end    end
    redirect_to @event, notice: 'Sales imported.'
  end

  private

  def set_event
    @event = Event.find(params[:id] || params[:event_id])
  end

  def event_params
    params.require(:event).permit(:title, :event_box_office, :address, :datetime, :description, :event_site_url, :event_avatar)
  end
end
