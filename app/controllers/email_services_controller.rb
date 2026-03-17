class EmailServicesController < ApplicationController
  def new
    @event = Event.find_by(id: params[:event_id])
    @guest = Guest.find_by(id: params[:guest_id])
    @email_service = EmailService.new
    
    # This is the engine that pulls the template content into the email composer
    if params[:template_id].present?
      @template = EmailTemplate.find_by(id: params[:template_id])
      if @template
        @email_service.subject = @template.subject
        @email_service.body = @template.body
      end
    end
    
    # Safety check: if no guest is found, redirect back to prevent crash
    if @guest.nil? && @event.present?
      redirect_to event_path(@event), alert: "Please select a valid guest."
    end
  end

  def create
    # Logic for sending the actual email goes here
    # For now, we ensure the "New" view loads with the correct data
  end
end
