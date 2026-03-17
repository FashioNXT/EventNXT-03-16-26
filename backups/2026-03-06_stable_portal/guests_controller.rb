# app/controllers/guests_controller.rb
class GuestsController < ApplicationController
  before_action :set_event
  # FIXED: Included :show and :destroy in the before_action filter
  before_action :set_guest, only: [:show, :edit, :update, :destroy, :send_referral_invites]

  def new
    @guest = @event.guests.build
  end

  # STABILIZATION: Added show action to prevent NilClass errors if GET is triggered
  def show
    # @guest and @event are set by before_action
  end

  def send_referral_invites
    referral_list = params[:referrals] || []
    friend_template = EmailTemplate.find_by(name: 'Referred Guest Invitation')

    referral_list.each do |ref|
      next if ref[:email].blank?
      
      friend = @event.guests.find_or_create_by(email: ref[:email]) do |g|
        full_name = ref[:name].to_s.split(' ')
        g.first_name = full_name.first
        g.last_name = full_name.last || "Guest"
        g.category = "Referred"
        g.referral_status = "Invited"
      end

      if friend_template
        GuestMailer.with(
          guest: friend, 
          event: @event, 
          template: friend_template,
          referrer_name: "#{@guest.first_name} #{@guest.last_name}"
        ).custom_email.deliver_now
      end
    end

    @guest.update(referral_status: "Active", is_referrer: true)
    redirect_to event_path(@event), notice: "Referral handshake complete. Invitations sent to friends!"
  end

  def add_to_referrals
    @guest = @event.guests.find_by(id: params[:id]) || @event.guests.find_or_initialize_by(email: params[:email])
    @guest.first_name = params[:first_name] if params[:first_name].present?
    @guest.last_name  = params[:last_name]  if params[:last_name].present?
    @guest.is_referrer = true
    @guest.referral_status ||= "Pending"
    @guest.tickets_purchased ||= 0
    @guest.total_amount ||= 0.0

    if @guest.save
      redirect_back(fallback_location: event_path(@event), notice: "Added to Referral Rewards.")
    else
      redirect_back(fallback_location: event_path(@event), alert: "Error: #{@guest.errors.full_messages.join(', ')}")
    end
  end

  def edit
  end

  def create
    @guest = @event.guests.build(guest_params)
    @guest.category = "General"
    if @guest.save
      redirect_to event_path(@event), notice: 'Guest saved.'
    else
      render :new
    end
  end

  def update
    if @guest.update(guest_params)
      redirect_to event_path(@event), notice: 'Guest updated.'
    else
      render :edit
    end
  end

  def destroy
    if @guest.destroy
      # Return to the Portal view immediately after deletion
      redirect_to event_path(@event), notice: 'Guest deleted.'
    else
      redirect_to event_path(@event), alert: 'Failed to delete guest.'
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
    params.require(:guest).permit(
      :first_name, :last_name, :email, :affiliation, :category, 
      :section, :alloted_seats, :commited_seats, :perks, :comments, 
      :is_referrer, :referral_status, :tickets_purchased, :total_amount, 
      :reward_input, :reward_earned, :reward_type
    )
  end
end