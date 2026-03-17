EmailTemplate.destroy_all
# This resets the auto-increment counter in SQLite so the first record IS ID=1
ActiveRecord::Base.connection.execute("DELETE FROM sqlite_sequence WHERE name='email_templates'")

templates = [
  { name: 'RSVP Invitation', subject: 'Invitation for {{event_name}}', body: "Dear {{guest_name}},\n\nYou are invited to {{event_name}}! Please RSVP using this link: {{rsvp_link}}" },
  { name: 'Referral Invitation', subject: 'Refer your friends to {{event_name}}', body: "Hi {{guest_name}},\n\nInvite your friends to {{event_name}} using your unique link: {{referral_link}}" },
  { name: 'Invitation Email', subject: 'Official Invite: {{event_name}}', body: "Hello {{guest_name}},\n\nWe would love to see you at {{event_name}}. Details: {{event_description}}" },
  { name: 'Information Email', subject: 'Event Update: {{event_name}}', body: "Hi {{guest_name}},\n\nHere is some updated information regarding {{event_name}}." },
  { name: 'RSVP Expiration Email', subject: 'Action Required: {{event_name}} RSVP Expiring', body: "Hi {{guest_name}},\n\nYour RSVP for {{event_name}} is expiring soon. Click here: {{rsvp_link}}" },
  { name: 'Referral Rewards', subject: 'Your Reward for {{event_name}}', body: "Congrats {{guest_name}}!\n\nYou earned a reward for referring friends to {{event_name}}." }
]

templates.each { |t| EmailTemplate.create!(t) }
puts "Database synchronized. Total templates: #{EmailTemplate.count}"
