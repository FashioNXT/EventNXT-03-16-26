class EventMailer < ApplicationMailer
  def general_email
    mail(to: params[:recipient_email], subject: params[:subject]) do |format|
      format.html { render inline: params[:body] }
    end
  end

  def referred_person_email
    @event = params[:event]
    @friend_name = params[:friend_name]
    @referrer = params[:referrer]
    @template = params[:template]
    @ref_code = params[:ref_code]
    @box_office_url = "#{@event.event_box_office}?ref=#{@ref_code}"

    @body = @template.body.dup
    @body.gsub!("{{referred_friend_name}}", @friend_name || "")
    @body.gsub!("{{guest_name}}", "#{@referrer.first_name} #{@referrer.last_name}")
    @body.gsub!("{{event_name}}", @event.title || "")
    @body.gsub!("{{referral_link}}", @box_office_url)

    subject = @template.subject.gsub("{{guest_name}}", @referrer.first_name)
                               .gsub("{{event_name}}", @event.title || "")

    mail(to: params[:recipient_email], subject: subject) do |format|
      format.html { render inline: @body }
    end
  end
end
