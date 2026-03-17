class EventsController < ApplicationController
  skip_before_action :check_portal_session, only: [:set_role], raise: false

  def set_role
    user = User.find_by(email: params[:email])
    if user
      session[:user_id] = user.id
      session[:user_role] = params[:role]
      redirect_to events_path
    else
      redirect_to root_path, alert: "User not recognized."
    end
  end

  def index
    @events = Event.all
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    if @event.save
      redirect_to events_path, notice: "Event created successfully."
    else
      render :new
    end
  end

  def show
    @event = Event.find(params[:id])
  end

  private

  def event_params
    params.require(:event).permit(
      :title, :address, :description, :datetime, 
      :event_site_url, :ticket_url, :ticket_source, 
      :event_box_office, :external_event_id, :event_avatar
    )
  end
end
