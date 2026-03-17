# Template 1: Pull from the student's specific HTML file
rsvp_body = File.read(Rails.root.join('app', 'views', 'email_services', 'email_templates', 'rsvp_invitation_email.html.erb')) rescue "Hi, please RSVP: {{rsvp_link}}"

templates = [
  { id: 1, name: "RSVP Invitation", subject: "RSVP Invitation", body: rsvp_body },
  { id: 2, name: "Referral Invitation", subject: "Invite Your Friends!", body: "Hello, <br>Invite your friends using this link: <a href=\"{{referral_link}}\">Refer a friend</a>.<br>Best," },
  { id: 3, name: "Invitation Email", subject: "Official Invite: {{event_name}}", body: "Hi,\n\nPlease join us for {{event_name}}." },
  { id: 4, name: "Information Email", subject: "Update: {{event_name}}", body: "Hi,\n\n[Organizer Message]" },
  { id: 5, name: "RSVP Expiration Email", subject: "Expiring Soon: {{event_name}}", body: "Hi,\n\nYour RSVP for {{event_name}} expires in 3 days." },
  { id: 6, name: "Referral Rewards", subject: "Your Rewards for {{event_name}}", body: "Hi,\n\nThank you for referring friends! {{referral_link}}" }
]

templates.each do |t|
  template = EmailTemplate.find_or_initialize_by(id: t[:id])
  template.update!(name: t[:name], subject: t[:subject], body: t[:body])
end
puts "Database synced with student migration logic for Templates 1 & 2."
