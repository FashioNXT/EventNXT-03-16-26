class User < ApplicationRecord
  devise :database_authenticatable, :validatable, :omniauthable, 
         omniauth_providers: [Constants::Events360::SYM, Constants::Eventbrite::SYM]
validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :uid, presence: true, if: -> { provider.present? }
  
  has_many :events, dependent: :destroy
end
