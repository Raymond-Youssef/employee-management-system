Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      post 'auth/login', to: 'auth#login'
      post 'auth/register', to: 'auth#register'

      resources :employees do
        resources :feedbacks, only: %i[create index]
        resources :absence_requests, only: %i[create index update]
      end

      get 'profile', to: 'employees#current'
    end
  end
end
