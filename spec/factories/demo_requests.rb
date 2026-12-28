FactoryBot.define do
  factory :demo_request do
    name { FFaker::NameBR.name }
    email { FFaker::Internet.email }
    company { FFaker::Company.name }
    segment { DemoRequestOptions.segments.sample }
    intent { DemoRequestOptions.intents.sample }
    locale { "pt-BR" }
    message { FFaker::Lorem.sentence }

    trait :specialist do
      intent { "specialist" }
    end
  end
end
