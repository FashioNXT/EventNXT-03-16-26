class EmailTemplate < ApplicationRecord
  belongs_to :event

  def render_subject(object, event)
    interpolate(subject, object, event)
  end

  def render_body(object, event)
    interpolate(body, object, event)
  end

  private

  def interpolate(text, object, event)
    return "" if text.blank?

    text.gsub(/\{\{(.*?)\}\}/) do |match|
      tag = $1.strip.downcase
      case tag
      when "guest_name", "name"
        object.respond_to?(:first_name) ? "#{object.first_name} #{object.last_name}" : (object.respond_to?(:referred_friend_name) ? object.referred_friend_name : "Guest")
      when "event_name"
        event.title
      when "event_datetime"
        event.datetime ? event.datetime.strftime("%B %d, %Y") : ""
      when "rsvp_link"
        t = nil
        if object.respond_to?(:rsvp_token) && object.rsvp_token.present?
          t = object.rsvp_token
        elsif object.respond_to?(:token) && object.token.present?
          t = object.token
        end
        token_to_use = t.present? ? t : Array.new(8){rand(10)}.join
        "http://localhost:3002/rsvp/#{token_to_use}"
      when "section"
        object.respond_to?(:section) ? (object.section.presence || "General") : "General"
      when "allotted_seats"
        object.respond_to?(:total_count) ? object.total_count : (object.respond_to?(:allotted_seats) ? object.allotted_seats : "1")
      when "referral_link"
        if object.respond_to?(:referred_friend_name) && object.referred_friend_name.present?
          base_url = event.event_box_office.presence || "www.FashioNXT.com/Tickets"
          ref = object.respond_to?(:ref_code) && object.ref_code.present? ? object.ref_code : Array.new(8){rand(10)}.join
          separator = base_url.include?("?") ? "&" : "?"
          "#{base_url}#{separator}ref=#{ref}"
        else
          email_p = object.respond_to?(:email) ? ERB::Util.url_encode(object.email) : ""
          "http://localhost:3002/events/#{event.id}?referrer_email=#{email_p}"
        end
      else
        match
      end
    end
  end
end
