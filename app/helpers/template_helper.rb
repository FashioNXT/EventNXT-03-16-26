module TemplateHelper
  def render_template(content, guest)
    return "" if content.blank? || guest.nil?
    
    rsvp_url = "http://localhost:3002/rsvp/#{guest.rsvp_link || guest.id}"
    
    content.gsub('{{guest_name}}', guest.first_name.to_s)
           .gsub('{{referral_link}}', rsvp_url)
           .html_safe
  end
end
