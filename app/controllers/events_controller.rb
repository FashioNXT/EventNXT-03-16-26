class EventsController < ApplicationController
  before_action :set_event, only: [:show, :send_email, :confirm_send_email]
  def index
    @events = Event.all
  end

  def show
    @guests = @event.guests.order(created_at: :desc)
    @email_templates = EmailTemplate.where(event_id: @event.id)
  end

  def send_email
    @template = EmailTemplate.find(params[:template_id])
    if params[:referral_id].present?
      @object = Referral.find(params[:referral_id])
      @guest = @object.guest
    else
      @guest = Guest.find(params[:guest_id])
      @object = @guest
    end
    renderer = EmailRendererService.new(@template, @object, @event, nil, request.base_url)
    @rendered_subject = renderer.render_subject
    @rendered_body = renderer.render_body
  end

  def confirm_send_email
    @template = EmailTemplate.find(params[:template_id])
    referral = params[:referral_id].present? ? Referral.find(params[:referral_id]) : nil
    guest = params[:guest_id].present? ? Guest.find(params[:guest_id]) : referral&.guest

    # Trigger the Mailer with the Safe Box parameters
    GuestMailer.with(
      template: @template,
      guest: guest,
      event: @event,
      referral: referral,
      base_url: request.base_url
    ).custom_email.deliver_now

    redirect_to event_path(@event), notice: "Email sent successfully to #{referral&.email || guest&.email}"
  end

  private

  def set_event
    @event = Event.find(params[:id])
  end
end
