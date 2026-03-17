require Rails.root.join('lib/omniauth/strategies/events360.rb')
require Rails.root.join('lib/omniauth/strategies/cast_nxt.rb')
require Rails.root.join('lib/omniauth/strategies/pla_nxt.rb')
require Rails.root.join('lib/omniauth/strategies/event_nxt.rb')
# frozen_string_literal: true

require Rails.root.join('lib', 'omniauth', 'strategies', 'eventbrite.rb')

# Assuming you have not yet modified this file, each configuration option below
# is set to its default value. Note that some are commented out while others
# are not: uncommented lines are intended to protect your configuration from
# breaking changes in upgrades (i.e., in the event that future versions of
# Devise change the default values for those options).
#
# Use this hook to configure devise mailer, warden hooks and so forth.
# Many of these configuration options can be set straight in your model.
Devise.setup do |config|
  # ==> Mailer Configuration
  config.mailer_sender = 'please-change-me-at-config-initializers-devise@example.com'

  # ==> ORM configuration
  require 'devise/orm/active_record'

  # ==> Configuration for any authentication mechanism
  config.case_insensitive_keys = [:email]
  config.strip_whitespace_keys = [:email]

  # ==> Navigation configuration
  # The default HTTP method used to sign out a resource. Default is :delete.
  config.sign_out_via = :delete

  # ==> OmniAuth
  
  # UMBRELLA PORTAL: The Parent "Loose Wrapper"
  config.omniauth :events360,
    Constants::EventNXT::CLIENT_ID,
    Constants::EventNXT::CLIENT_SECRET,
    strategy_class: OmniAuth::Strategies::Events360

  # CHILD APP: EventNXT
  config.omniauth :eventnxt,
    Constants::EventNXT::CLIENT_ID,
    Constants::EventNXT::CLIENT_SECRET,
    strategy_class: OmniAuth::Strategies::EventNxt

  # CHILD APP: CastNXT
  config.omniauth :castnxt,
    Constants::CastNXT::CLIENT_ID,
    Constants::CastNXT::CLIENT_SECRET,
    strategy_class: OmniAuth::Strategies::CastNxt

  # CHILD APP: PlaNXT
  config.omniauth :planxt,
    Constants::PlaNXT::CLIENT_ID,
    Constants::PlaNXT::CLIENT_SECRET,
    strategy_class: OmniAuth::Strategies::PlaNxt

  # THIRD-PARTY: Eventbrite
  config.omniauth :eventbrite,
    Constants::Eventbrite::CLIENT_ID,
    Constants::Eventbrite::CLIENT_SECRET,
    strategy_class: OmniAuth::Strategies::Eventbrite

  OmniAuth.config.logger = Rails.logger

  # ==> Hotwire/Turbo configuration
  config.responder.error_status = :unprocessable_entity
  config.responder.redirect_status = :see_other
end