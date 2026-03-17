class EmailServicesController < ApplicationController
  def index
    @event = Event.find_by(id: params[:event_id]) || Event.first
    # Exact names from the student demo at 01:30
    @email_templates = [
      { name: "RSVP Invitation", subject: "RSVP Invitation" },
      { name: "Referral Invitation", subject: "Invite Your Friends!" },
      { name: "Invitation Email", subject: "Official Invite: {{event_name}}" },
      { name: "Information Email", subject: "Update: {{event_name}}" },
      { name: "RSVP Expiration Email", subject: "Expiring Soon: {{event_name}}" },
      { name: "Referral Rewards", subject: "Your Rewards for {{event_name}}" }
    ].map { |t| OpenStruct.new(t) }
  end
end
