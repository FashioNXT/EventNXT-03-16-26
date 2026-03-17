Rails.application.routes.draw do
  devise_for :users
  
  # Handshake route for EventNXT RSVP links
  get '/book_seats/:rsvp_link', to: 'tickets#book_seats', as: :book_seats
  
  # This line creates 'tickets_path' for the POST request
  resources :tickets, only: [:create]
  
  resources :email_templates 
  resources :events do
    resources :seats 
    resources :guests do
      collection { post :import }
    end
    member do
      post :send_embedded_email
      post :import_box_office
    end
  end
  root "events#index"
end