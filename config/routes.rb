Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "sitemap.xml" => "seo#sitemap", as: :sitemap, defaults: { format: :xml }
  get "robots.txt" => "seo#robots", as: :robots, defaults: { format: :text }
  get "rollbar/test" => "rollbar#test" if Rails.env.development?

  # One set of named routes per language: pt_home_path, en_home_path, es_home_path...
  # Views use the locale-aware helpers in SiteHelper instead of these names.
  {
    pt: { locale: "pt-BR", prefix: nil,  products: "produtos",  solutions: "solucoes",   demo: "demonstracao" },
    en: { locale: "en",    prefix: "en", products: "products",  solutions: "solutions",  demo: "demo" },
    es: { locale: "es",    prefix: "es", products: "productos", solutions: "soluciones", demo: "demostracion" }
  }.each do |name, site|
    scope path: site[:prefix], as: name, defaults: { locale: site[:locale] } do
      get "/", to: "home#show", as: :home
      get "#{site[:products]}/:slug", to: "products#show", as: :product
      get "#{site[:solutions]}/:slug", to: "solutions#show", as: :solution
      get site[:demo], to: "demo_requests#new", as: :demo
      post site[:demo], to: "demo_requests#create", as: nil
      post "chat", to: "chat_messages#create", as: :chat
    end
  end

  root to: "home#show", defaults: { locale: "pt-BR" }
end
