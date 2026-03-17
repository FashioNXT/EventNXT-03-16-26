class EmailRendererService
  def initialize(template, object, event, friend_name = nil, base_url = nil)
    @template = template
    @object = object
    @event = event
    @friend_name = friend_name
    @base_url = base_url || "http://localhost:3002"
  end

  def render_body
    perform_replacements(@template.body.to_s)
  end

  def render_subject
    perform_replacements(@template.subject.to_s)
  end

  private

  def perform_replacements(text)
    result = text.dup
    
    # 1. Identify the Guest (The Referrer)
    g_name = "Your Friend"
    if @object.respond_to?(:first_name) && @object.first_name.present?
      g_name = "#{@object.first_name} #{@object.last_name}".strip
    elsif @object.respond_to?(:referrer_name) && @object.referrer_name.present?
      g_name = @object.referrer_name
    end

    # 2. Identify the Friend
    f_name = @friend_name || (@object.respond_to?(:referred_friend_name) ? @object.referred_friend_name : "Friend")
    f_name = "Friend" if f_name.blank?

    # 3. Determine the Link
    t_name = @template.name.to_s
    if t_name.include?("Referred Person") || @object.is_a?(Referral)
      # Monopoly Logic: Friend -> Box Office
      code = @object.respond_to?(:ref_code) ? @object.ref_code : @object.id
      box_office = @event.event_box_office.to_s
      connector = box_office.include?('?') ? '&' : '?'
      link = "#{box_office}#{connector}ref=#{code}"
    elsif t_name.include?("Referral Invitation")
      # Referrer -> Portal
      email = @object.respond_to?(:email) ? @object.email : ""
      link = "#{@base_url}/events/#{@event.id}/referral_portal?referrer_email=#{CGI.escape(email.to_s)}"
    else
      # RSVP
      token = @object.respond_to?(:rsvp_link) ? @object.rsvp_link : ""
      link = "#{@base_url}/rsvp/#{token}"
    end

    # 4. Execute Replacements
    result.gsub!('{{guest_name}}', g_name)
    result.gsub!('{{referred_friend_name}}', f_name)
    result.gsub!('{{event_name}}', @event.title.to_s)
    result.gsub!('{{referral_link}}', link)
    result.gsub!('{{rsvp_link}}', link)
    
    # 5. Missing Event & Guest Tags
    result.gsub!("{{event_url}}", @event.event_site_url.to_s)
    result.gsub!("{{box_office_url}}", @event.event_box_office.to_s)
    if @object.respond_to?(:alloted_seats)
      result.gsub!("{{allotted_seats}}", @object.alloted_seats.to_s)
    end

    result.gsub!(/\{\{.*?\}\}/, "") # Safe Box: Remove unmapped tags
    result
  end
end
