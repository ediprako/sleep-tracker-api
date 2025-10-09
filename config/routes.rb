Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  namespace :api do
    namespace :v1 do
      resources :sleep_records, only: [ :index ] do
        collection do
          post :clock_in
          patch :clock_out
        end
      end

      namespace :follows do
        post :follow
        delete "unfollow/:followed_id", action: :unfollow
      end

      namespace :friends do
        get :sleep_records
      end
    end
  end
end
