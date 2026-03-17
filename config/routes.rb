Rails.application.routes.draw do
  root 'events#index'
  get '/logout', to: 'sessions#destroy', as: :logout 
  get '/rsvp/:token', to: 'rsvps#show', as: :rsvp_page

  resources :events do
    member do
      get :referral_portal
      get :send_email
      post :confirm_send_email
      post :send_referral_to_friend, to: "events#invite_friend"
      post :invite_friend
      post :import_ticket_sales
      post :add_box_office_referral
    end

    resources :seats
    resources :email_templates
    resources :referrals
    resources :ticket_sales
    resources :emails
    resources :guests do
      collection do
        get :box_office
      end
    end
  end
end
