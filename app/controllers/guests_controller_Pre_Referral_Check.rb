class GuestsController < ApplicationController
  before_action :set_event
  before_action :set_guest, only: [:show, :edit, :update, :destroy, :send_referral_invites]

  def index
    @guests = @event.guests
  end

  def show
    @action_options = EmailTemplate.all.pluck(:name, :id)
    @referral_rewards = @event.guests.where(is_referrer: true).map do |referrer|
      referred_guests = @event.guests.where(referred_by_id: referrer.id)
      t_qty = 0
      t_amt = 0.0
      referred_guests.each do |rg|
        if rg.clicked_referral_at.present?
          sales = @event.ticket_sales.where(email: rg.email).where("purchase_date > ?", rg.clicked_referral_at)
          t_qty += sales.sum(:quantity)
          t_amt += sales.sum(:revenue)
        end
      end
      { id: referrer.id, first_name: referrer.first_name, last_name: referrer.last_name, email: referrer.email, tickets: t_qty, amount: t_amt }
    end
  end

  def new
    @guest = @event.build_guest
  end

  def edit
  end

  def create
    @guest = @event.guests.build(guest_params)
    if @guest.save
      redirect_to event_path(@event), notice: 'Guest was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @guest.update(guest_params)
      redirect_to event_path(@event), notice: 'Guest was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @guest.destroy
    respond_to do |format|
      format.html { redirect_to event_path(@event), notice: 'Guest was successfully deleted.', status: :see_other }
      format.turbo_stream { redirect_to event_path(@event), notice: 'Guest was successfully deleted.', status: :see_other }
    end
  end

  def import_csv
    file = params[:file]
    return redirect_to event_path(@event), alert: 'Please upload a CSV file.' if file.blank?
    begin
      CSV.foreach(file.path, headers: true) do |row|
        @event.guests.create!(row.to_h.slice('first_name', 'last_name', 'email', 'affiliation', 'category', 'section', 'alloted_seats', 'commited_seats', 'status'))
      end
      redirect_to event_path(@event), notice: 'Guests imported successfully.'
    rescue => e
      redirect_to event_path(@event), alert: "Error: #{e.message}"
    end
  end

  def send_email_invitation
    @guest = @event.guests.find(params[:id])
    GuestMailer.invitation_email(@guest, nil, @event).deliver_now
    @guest.update(status: 'Invited')
    redirect_to event_path(@event), notice: "Invitation sent to #{@guest.email}."
  end

  def send_referral_invites
    referral_list = params[:referrals] || []
    valid_emails = referral_list.map { |r| r["email"] }.reject(&:blank?)

    if valid_emails.any?
      valid_emails.each { |email| GuestMailer.referral_invitation(@guest, email, @event).deliver_now }
      @guest.update(status: 'Referral Sent')
      redirect_to event_path(@event), notice: "Referral invitation sent to: #{valid_emails.join(', ')}."
    else
      redirect_to event_path(@event), alert: "No valid friend emails were provided."
    end
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_guest
    @guest = @event.guests.find(params[:id])
  end

  def guest_params
    params.require(:guest).permit(:first_name, :last_name, :email, :affiliation, :category, :section, :alloted_seats, :commited_seats, :status, :is_referrer, :referred_by_id)
  end
end
