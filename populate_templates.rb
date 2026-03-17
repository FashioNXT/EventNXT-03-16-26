templates = [
  {
    name: 'RSVP Invitation',
    subject: 'Exclusive Invitation: {{event_name}}',
    body: "Hello {{guest_name}},\n\nYou are cordially invited to {{event_name}}.\n\nPlease confirm your attendance by clicking the link below:\n{{rsvp_link}}\n\nWe look forward to seeing you!"
  },
  {
    name: 'Referral Invitation',
    subject: 'Share the style: {{event_name}}',
    body: "Hi {{guest_name}},\n\nKnow someone who would love {{event_name}}? Invite them using your unique referral link:\n{{referral_link}}\n\nHelp us grow the community!"
  },
  {
    name: 'Invitation Email',
    subject: 'Save the Date for {{event_name}}',
    body: "Dear {{guest_name}},\n\nMark your calendars for {{event_name}} on {{event_date}}.\n\nMore details to follow."
  },
  {
    name: 'Information Email',
    subject: 'Important Update regarding {{event_name}}',
    body: "Hi {{guest_name}},\n\nWe have an update for you regarding {{event_name}}:\n\n{{event_description}}\n\nStay tuned for more!"
  },
  {
    name: 'RSVP Expiration Email',
    subject: 'Final Call: RSVP for {{event_name}}',
    body: "Hi {{guest_name}},\n\nThis is a reminder that your invitation to {{event_name}} is expiring soon. Please secure your spot now:\n{{rsvp_link}}"
  },
  {
    name: 'Referral Rewards',
    subject: 'You earned a reward for {{event_name}}!',
    body: "Congratulations {{guest_name}}!\n\nThanks to your referrals, you have earned a special reward for {{event_name}}. View your status here:\n{{referral_link}}"
  }
]

templates.each do |data|
  template = EmailTemplate.find_by(name: data[:name])
  if template
    template.update!(subject: data[:subject], body: data[:body])
    puts "Updated: #{data[:name]}"
  else
    EmailTemplate.create!(data)
    puts "Created: #{data[:name]}"
  end
end
