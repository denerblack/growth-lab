Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :experiments do
    member do
      patch :start   # liga o experimento (status -> running)
      patch :stop    # kill switch (status -> stopped)
      post :simulate # gera tráfego sintético pra ver as stats se moverem
    end

    # A "landing" do experimento: atribui variante, registra exposure e
    # permite "converter". É o que um usuário real veria.
    resource :landing, only: [:show], controller: "landings" do
      post :convert
    end
  end

  root "experiments#index"
end
