class ReferralsController < ApplicationController
  before_action :set_event

  def create
    @referrer = @event.guests.find_by(id: params[:guest_id])
    
    if @referrer.nil?
      return redirect_to event_path(@event), alert: "Guest not found."
    end

    # find_or_initialize ensures we dont create duplicates for the same guest
    @referral = @event.referrals.find_or_initialize_by(guest_id: @referrer.id)

    if @referral.new_record?
      @referral.assign_attributes(
        email: @referrer.email,
        name: "#{@referrer.first_name} #{@referrer.last_name}",
        referred_friend_name: "#{@referrer.first_name} #{@referrer.last_name}",
        referrer_name: "#{@referrer.first_name} #{@referrer.last_name}",
        referrer_email: @referrer.email,
        status: "Awaiting Click",
        referred: "Pending",
        # ref_code is an integer in your schema! Using a random number instead of hex.
        ref_code: rand(100_000..999_999)
      )
      
      if @referral.save
        flash[:notice] = "Guest added to Referral Ledger."
      else
        flash[:alert] = "Error: #{@referral.errors.full_messages.join(", ")}"
      end
    else
      flash[:notice] = "Guest is already in the Ledger."
    end

    redirect_to event_path(@event)
  end

  def add_box_office_referral
  email = params[:email].downcase
  # Try to find a guest, or create a placeholder name from email
  @referrer = @event.guests.find_by(email: email)
  name = @referrer ? "#{@referrer.first_name} #{@referrer.last_name}" : email.split("@").first.capitalize

  @referral = @event.referrals.find_or_initialize_by(email: email)
  
  if @referral.new_record?
    @referral.assign_attributes(
      name: name,
      referred_friend_name: name,
      referrer_name: name,
      referrer_email: email,
      status: "Awaiting Click",
      referred: "Pending",
      ref_code: rand(100_000..999_999)
    )
    @referral.save
  end
  head :ok # Background task needs no redirect
end

  private
  def set_event
    @event = Event.find(params[:event_id])
  end
end
