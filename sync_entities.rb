names = [
  "RSVP Invitation", "Referral Invitation", "Invitation Email", 
  "Information Email", "RSVP Expiration Email", "Referral Rewards"
]

names.each do |t_name|
  EmailTemplate.find_or_create_by!(name: t_name) do |t|
    t.subject = "Subject for #{t_name}"
    t.body = "This is the unique body for #{t_name}."
  end
end
puts "Entities Synced: #{EmailTemplate.pluck(:name).join(', ')}"
