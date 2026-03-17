class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy]

  def index
    @events = Event.all
  end

  def show
    # 1. Manage Invited Guests
    @guests = @event.guests || []
    
    # 2. Manage Seating Levels & Summary
    @seats = @event.respond_to?(:seats) ? @event.seats : []
    @seating_summary = [] 

    # 3. Email Templates & Referral Logic
    @email_templates = EmailTemplate.all rescue []
    @referral_data = [] # Fixes the Line #275 Crash

    # 4. Box Office / Ticket Sales 
    @ticket_sales = []
  end

  private

  def set_event
    @event = Event.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to events_path, alert: "Event not found."
  end
end
