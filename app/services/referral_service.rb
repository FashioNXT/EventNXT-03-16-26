class ReferralService
  def self.create_for_box_office(event, email, name, base_url)
    puts "DEBUG: Creating referral for #{email}..."
    return if email.blank?
    
    referral = event.referrals.find_or_create_by!(email: email.downcase) do |r|
      r.referrer_name = name || email.split('@').first
      r.referrer_email = email.downcase
      r.ref_code = Digest::MD5.hexdigest(email.downcase)[0..7]
      r.status = "Active"
    end
    
    "#{base_url}/events/#{event.id}?ref=#{referral.ref_code}"
  end
end
