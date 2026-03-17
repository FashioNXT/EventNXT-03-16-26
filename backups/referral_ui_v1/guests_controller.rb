class GuestsController < ApplicationController
  before_action :set_event
  before_action :set_guest, only: [:edit, :update, :destroy]

  def new
    @guest = @event.guests.build
  end

  def edit
    # This defines @guest for the form, fixing the 10:57 PM crash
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

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_guest
    @guest = @event.guests.find(params[:id])
  end

end
# Look for the guest_params method at the bottom of your controller and update it:

  private

  def guest_params
    params.require(:guest).permit(:first_name, :last_name, :email, :affiliation, :category, :section, :alloted_seats, :commited_seats, :perks, :comments)
  end
  def add_to_referrals
    @guest = Guest.find(params[:id])
    # We set a flag or just ensure they are part of the referral calculation
    @guest.update(is_referrer: true) 
    redirect_to event_path(params[:event_id]), notice: "#{@guest.first_name} added to Referral Rewards table."
  end
  def add_to_referrals
    @guest = Guest.find(params[:id])
    # We set a flag or just ensure they are part of the referral calculation
    @guest.update(is_referrer: true) 
    redirect_to event_path(params[:event_id]), notice: "#{@guest.first_name} added to Referral Rewards table."
  end
  def add_to_referrals
    @guest = Guest.find(params[:id])
    # Simply flag this guest so they appear in the Manage Referrals table
    @guest.update(is_referrer: true)
    redirect_to event_path(params[:event_id]), notice: "Guest copied to Manage Referrals."
  end
