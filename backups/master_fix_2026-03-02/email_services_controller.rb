class EmailServicesController < ApplicationController
  before_action :set_email_service, only: [:show, :edit, :update, :destroy]

  def send_email
    email_service = EmailService.find(params[:id])
    event = Event.find(email_service.event_id)
    guest = Guest.find(email_service.guest_id)

    full_url = URI.join(Constants::APP_URL, book_seats_path(guest.rsvp_link)).to_s
    
    referral_url = Rails.application.routes.url_helpers.new_referral_url(
      host: ENV['APP_URL'], 
      random_code: guest.rsvp_link
    )

    updated_body = email_service.body.gsub('PLACEHOLDER_LINK', referral_url)

    ApplicationMailer.send_email(
      email_service.to, 
      email_service.subject, 
      updated_body, 
      event, 
      guest, 
      full_url,
      referral_url
    ).deliver_later

    flash[:success] = "Email sent successfully to #{guest.email}!"
    email_service.update(sent_at: Time.current)
    redirect_to email_services_url
  end

  def index
    @email_services = EmailService.all
    @sent_emails = EmailService.where.not(sent_at: nil)
    @unsent_emails = EmailService.where(sent_at: nil)
    @email_templates = EmailTemplate.all
  end

  def new
    @email_service = EmailService.new
    @events = Event.all
  end

  def create
    @email_service = EmailService.new(email_service_params)
    if @email_service.save
      redirect_to email_services_url, notice: "Email service was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def add_email_template
    email_template_params = params.permit(:name, :subject, :body)
    @email_template = EmailTemplate.new(email_template_params)
    if @email_template.save
      redirect_to email_services_url, notice: "Template created."
    else
      render :new_email_template
    end
  end

  def render_template
    email_template = EmailTemplate.find(params[:id])
    render json: { subject: email_template.subject, body: email_template.body }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Template not found" }, status: :not_found
  end

  private

  def set_email_service
    @email_service = EmailService.find(params[:id])
  end

  def email_service_params
    params.require(:email_service).permit(:email_template_id, :to, :subject, :body, :sent_at, :event_id, :guest_id)
  end
end
