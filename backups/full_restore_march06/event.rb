class Event < ApplicationRecord
  has_many :ticket_sales, dependent: :destroy
  has_many :guests, dependent: :destroy
  has_many :seats, dependent: :destroy
end
