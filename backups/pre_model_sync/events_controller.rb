class EventsController < ApplicationController
  before_action :set_event, only: [:show, :edit, :update, :destroy]

  def show
    @guests = @event.guests
    @seats = @event.seats
    @email_templates = EmailTemplate.all # Powers the 7-template page
    @ticket_sales = @event.ticket_sales
    @referral_data = @event.referral_data rescue []
    
    # Logic for the Action Pulldown
    @action_options = ['Template 1', 'Template 2', 'Template 3', 'Template 4', 'Template 5', 'Template 6']
  end

  def index
    @events = Event.all
  end

  private
  def set_event
    @event = Event.find(params[:id])
  end
end
