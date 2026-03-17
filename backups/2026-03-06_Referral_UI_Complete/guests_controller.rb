class GuestsController < ApplicationController
  before_action :set_event
  # Keep add_to_referrals excluded from set_guest to handle ID: 0 from Box Office
  before_action :set_guest, only: [:edit, :update, :destroy]

  def new
    @guest = @event.guests.build
  end

  def add_to_referrals
    # 1. Identify identity from ID or Email
    @guest = @event.guests.find_by(id: params[:id]) || @event.guests.find_or_initialize_by(email: params[:email])

    # 2. Update identity and referral flags
    @guest.first_name = params[:first_name] if params[:first_name].present?
    @guest.last_name  = params[:last_name]  if params[:last_name].present?
    
    # 3. These require the migration to be run first
    @guest.is_referrer = true
    @guest.referral_status ||= "Pending"
    @guest.tickets_purchased ||= 0
    @guest.total_amount ||= 0.0

    if @guest.save
      redirect_back(fallback_location: event_path(@event), notice: "Added to Referral Rewards.")
    else
      # Provides specific feedback if the save fails
      redirect_back(fallback_location: event_path(@event), alert: "Could not add to Referrals: #{@guest.errors.full_messages.join(', ')}")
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
    @guest = @event.guests.find(params[:id])
    @guest.destroy
    redirect_to event_path(@event), notice: 'Guest deleted.'
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_guest
    @guest = @event.guests.find(params[:id])
  end

  def guest_params
    # Permitting the new 8-column tracking fields
    params.require(:guest).permit(
      :first_name, :last_name, :email, :affiliation, :category, 
      :section, :alloted_seats, :commited_seats, :perks, :comments, 
      :is_referrer, :referral_status, :tickets_purchased, :total_amount, 
      :reward_input, :reward_earned
    )
  end
end