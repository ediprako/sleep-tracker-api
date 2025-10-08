FactoryBot.define do
  factory :user do
    name { "User #{rand(1000)}" }
  end
end
