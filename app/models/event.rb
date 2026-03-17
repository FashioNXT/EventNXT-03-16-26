class Event < ApplicationRecord
  belongs_to :user
  
  # These lines tell Rails how to talk to the other tables
  has_many :email_templates, dependent: :destroy
  has_many :seats, dependent: :destroy
  has_many :guests, dependent: :destroy
  has_many :referrals, dependent: :destroy
  has_many :ticket_sales, dependent: :destroy
end
