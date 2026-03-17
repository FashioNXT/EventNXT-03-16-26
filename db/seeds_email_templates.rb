templates = [
  { 
    name: "Invitation Email", 
    subject: "You are invited to {{event_name}}", 
    body: "Hi,\n\nYou are invited to {{event_name}}. Please RSVP here: {{rsvp_link}}" 
  },
  { 
    name: "Information Email", 
    subject: "Update regarding {{event_name}}", 
    body: "Hi,\n\nMessage from the organizer: {{message}}" 
  },
  { 
    name: "RSVP Expiration Email", 
    subject: "Action Required: Your RSVP expires soon", 
    body: "Hi,\n\nYour invitation for {{event_name}} will expire in 3 days. RSVP here: {{rsvp_link}}" 
  },
  { 
    name: "Referral Rewards", 
    subject: "Earn rewards for sharing {{event_name}}", 
    body: "Hi,\n\nShare {{event_name}} with friends! If they buy tickets, you earn rewards.\n\nTicket Link: {{referral_link}}" 
  }
]

templates.each do |t|
  EmailTemplate.find_or_create_by!(name: t[:name]) do |template|
    template.subject = t[:subject]
    template.body = t[:body]
  end
end
puts "Successfully seeded 4 mandatory templates."
