# Clear existing templates to avoid duplicates
EmailTemplate.destroy_all

templates = [
  {
    name: "RSVP Invitation",
    subject: "Invitation for {{event_name}}",
    body: "Hi {{guest_name}}, you are cordially invited to {{event_name}}. You have been alloted {{alloted_seats}} seats in the {{section}} section. Please RSVP here: {{rsvp_link}}"
  },
  {
    name: "Referral Invitation",
    subject: "Refer friends to {{event_name}}",
    body: "Hi {{guest_name}}, share the love! Use your unique link {{referral_link}} to invite friends and earn rewards like {{reward_input}}.\n\n**Invite a friend directly:**\nName: {{referred_friend_name}}\nEmail: {{referred_friend_email}}"
  },
  {
    name: "Invitation Email",
    subject: "Official Invite: {{event_name}}",
    body: "Greetings, this is your official invitation for {{event_name}}. Your package includes: {{perks}}. Click here to confirm: {{rsvp_link}}"
  },
  {
    name: "Information Email",
    subject: "Details for {{event_name}}",
    body: "Important update for {{event_name}}: Please note your section is {{section}}. Special Instructions: {{comments}}."
  },
  {
    name: "RSVP Expiration",
    subject: "Action Required: {{event_name}}",
    body: "Hi {{guest_name}}, your invitation for {{alloted_seats}} seats is expiring soon. Please secure your spot now: {{rsvp_link}}"
  },
  {
    name: "Referral Rewards",
    subject: "You've earned a reward!",
    body: "Congratulations! You have earned a reward: {{reward_earned}}. Thank you for referring your colleagues to {{event_name}}."
  },
  {
    name: "Referred Person Invitation",
    subject: "{{guest_name}} invited you!",
    body: "Hi {{referred_friend_name}}! Your friend {{guest_name}} thought you would enjoy {{event_name}}. Use this link to join them: {{referral_link}}"
  }
]

templates.each do |t|
  EmailTemplate.create!(t)
end

puts "Successfully seeded 7 synchronized email templates."