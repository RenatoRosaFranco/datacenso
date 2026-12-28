FactoryBot.define do
  factory :plan do
    modality { "inicial" }
    period { "monthly" }
    price { 0 }
    inclusions { [] }

    trait :pro do
      modality { "pro" }
    end

    trait :priced do
      price { 990 }
    end
  end
end
