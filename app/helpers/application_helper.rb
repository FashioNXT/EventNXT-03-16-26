module ApplicationHelper
  def parse_template(text, guest, event)
    return "" if text.blank?
    
    url = "http://localhost:3002/rsvp/#{guest.rsvp_link || guest.id}"
    
    text.gsub('{{guest_name}}', "#{guest.first_name}")
        .gsub('{{event_name}}', event.title)
        .gsub('{{referral_link}}', url)
        .gsub('{{rsvp_link}}', url)
        .html_safe
  end
end
