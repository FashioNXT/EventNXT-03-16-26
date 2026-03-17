# frozen_string_literal: true

# Referral
class Referral < ApplicationRecord
  belongs_to :event
  belongs_to :guest

  # INJECTED: Calculation for Phase III
  def reward_earned_calculation
    return 0.0 unless amount.present? && reward_input.present?
    
    if reward_type == "Percentage"
      (amount * (reward_input / 100.0)).round(2)
    elsif reward_type == "Flat"
      (reward_input * (tickets || 0)).to_f
    else
      0.0
    end
  end
end