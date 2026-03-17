module ReferralsHelper
  def render_referral_template(template_content, guest)
    return "" if template_content.blank?
    
    # Replace the placeholders with real data
    rendered = template_content.gsub('{{guest_name}}', guest.first_name.to_s)
                               .gsub('{{referral_link}}', "http://localhost:3002/rsvp/#{guest.rsvp_link || guest.id}")
    rendered.html_safe
  end
end
