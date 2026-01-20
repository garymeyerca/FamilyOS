Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root
  root "pages#home"

  # Adult auth
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  # Child auth
  get "family/:code", to: "sessions#family", as: :family_login
  get "family/:code/child/:id", to: "sessions#pin", as: :child_pin
  post "family/:code/child/:id", to: "sessions#pin_authenticate"

  # Signup
  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"

  # Dashboard
  get "dashboard", to: "dashboards#show"

  # Lists and Items
  resources :lists do
    resources :items, except: [:index, :show] do
      resources :checks, only: [:create, :destroy] do
        patch :verify, on: :member
      end
    end
  end

  # Family members
  resources :people, except: [:show]
end
