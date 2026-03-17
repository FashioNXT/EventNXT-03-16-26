class EmailTemplatesController < ApplicationController
  before_action :set_event
  before_action :set_template, only: [:show, :edit, :update, :destroy]

  def index
    @email_templates = EmailTemplate.all
  end

  def show
  end

  def new
    @email_template = EmailTemplate.new
  end

  def create
    @email_template = EmailTemplate.new(template_params)
    if @email_template.save
      redirect_to event_path(@event), notice: 'Template created successfully.'
    else
      render :new
    end
  end

  def edit
    @guest = Guest.find_by(id: params[:guest_id])
    
    if @guest
      # --- UPDATED MONOPOLY LOGIC ---
      if @email_template.name == 'Referral Invitation'
        # This is the link the Referrer clicks to see the "Invite Friends" boxes
        @active_link = "http://localhost:3002/events/#{@event.id}?referrer_email=#{@guest.email}"
      elsif @email_template.name == 'Referred Person Invitation'
        @active_link = "http://localhost:3002/events/#{@event.id}?ref=PREVIEW_CODE"
      else
        @active_link = "http://localhost:3002/book_seats/#{@guest.id}"
      end

      # --- INTERPOLATION ENGINE ---
      @preview_body = @email_template.body
        .gsub(/{{guest_name}}/, "#{@guest.first_name} #{@guest.last_name}")
        .gsub(/{{event_name}}/, @event.title || "the event")
        .gsub(/{{rsvp_(url|link)}}/, @active_link)
        .gsub(/{{referral_(url|link)}}/, @active_link)
        .gsub(/{{unique_referral_link}}/, @active_link)
        .gsub(/{{reward_input}}/, @guest.reward_input.to_s.presence || "[Your Reward]")
        .gsub(/{{event_owner_name}}/, "Event Team") 
        .gsub(/{{referred_friend_name}}/, "Friend Name")
        .gsub(/{{referred_friend_email}}/, "friend@email.com")
        .gsub(/{{alloted_seats}}/, @guest.alloted_seats.to_s)
        .gsub(/{{section}}/, @guest.section || "General")
        .gsub(/{{reward_earned}}/, "Reward Pending")

      @preview_subject = @email_template.subject
        .gsub(/{{event_name}}/, @event.title || "the event")
        .gsub(/{{guest_name}}/, "#{@guest.first_name} #{@guest.last_name}")
    else
      @preview_body = @email_template.body
      @preview_subject = @email_template.subject
    end
  end

  def update
    if @email_template.update(template_params)
      redirect_to event_path(@event), notice: 'Template updated successfully.'
    else
      render :edit
    end
  end

  def destroy
    @email_template.destroy
    redirect_to event_path(@event), notice: 'Template deleted.'
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_template
    @email_template = EmailTemplate.find(params[:id])
  end

  def template_params
    params.require(:email_template).permit(:name, :subject, :body)
  end
end
