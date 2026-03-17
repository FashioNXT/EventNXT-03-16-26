Rails.application.routes.draw do
  resources :events do
    resources :referrals, only: [:new, :create]
    get 'referral_thank_you', to: 'referrals#thank_you'
  end
  
  resources :email_templates
  # ... keeping your existing portal routes ...
  root 'events#index'
end
