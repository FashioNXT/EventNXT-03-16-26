templates = [
  { 
    name: "Invitation Email", 
    subject: "Invitation: {{event_name}}", 
    body: "Hi,\n\nYou are invited to {{event_name}}. Please RSVP here: {{rsvp_link}}" 
  },
  { 
    name: "Information Email", 
    subject: "Important Information: {{event_name}}", 
    body: "Hi,\n\n[Organizer, insert your message here]" 
  },
  { 
    name: "RSVP Expiration Email", 
    subject: "Action Required: Your RSVP for {{event_name}} expires soon", 
    body: "Hi,\n\nPlease RSVP. Your invitation will expire in 3 days. {{rsvp_link}}" 
  },
  { 
    name: "Referral Rewards", 
    subject: "Earn rewards for sharing {{event_name}}", 
    body: "Hi,\n\nPlease send your friends an invitation to {{event_name}}. You will receive rewards if any of your friends purchase tickets to the event.\n\nClick here to invite friends: {{referral_link}}" 
  }
]

templates.each do |t|
  temp = EmailTemplate.find_or_initialize_by(name: t[:name])
  temp.update!(subject: t[:subject], body: t[:body])
end
puts "4 Mandatory Templates updated with your specific requirements."
