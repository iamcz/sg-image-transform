Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get "cdn-cgi/image/:filters/:key", to: "images#transform",
    constraints: { filters: /[^\/]+/, key: /[a-z0-9]{28,}/ }

  get ":key", to: "images#show",
    constraints: { key: /[a-z0-9]{28,}/ }
end
