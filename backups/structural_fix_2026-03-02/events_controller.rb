class EventsController < ApplicationController
  skip_before_action :check_portal_session, only: [:set_role]
  before_action :set_scoped_event, only: [:show, :edit, :update, :destroy]

  def index
    @events = @current_user.events
  end

  def show
    @seats = @event.seats || []
    @guests = @event.guests || []
    # Using a safe check to ensure summary logic doesn't crash on new events
    @seating_summary = @event.respond_to?(:calculate_seating_summary) ? @event.calculate_seating_summary([]) : []
    @referral_data = @event.referrals || []
  end

  def new
    @event = @current_user.events.build
  end

  def edit
  end

  def set_role
    if params[:email].present?
      session[:userEmail] = params[:email]
      session[:userType] = params[:role]
      redirect_to root_path
    else
      redirect_to "http://localhost:3001"
    end
  end

  def create
    @event = @current_user.events.build(event_params)
    if @event.save
      # REDIRECT to the new event dashboard, not the index
      redirect_to event_path(@event), notice: 'Event successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @event.update(event_params)
      # REDIRECT to the dashboard after editing
      redirect_to event_path(@event), notice: 'Event successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @event.destroy
    redirect_to events_path, notice: 'Event successfully deleted.'
  end

  private

  def set_scoped_event
    @event = @current_user.events.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to events_path, alert: "Access Denied: Event not found or unauthorized."
  end

  def event_params
    params.require(:event).permit(:title, :address, :description, :datetime, :ticket_source, :event_avatar)
  end
end
