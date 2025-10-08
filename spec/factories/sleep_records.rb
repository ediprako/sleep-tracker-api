FactoryBot.define do
  factory :sleep_record do
    association :user
    sleep_at { 8.hours.ago }
    wake_at { Time.current }
    duration_seconds { 8.hours.to_i }

    trait :active do
      wake_at { nil }
      duration_seconds { nil }
    end

    trait :completed do
      sleep_at { 8.hours.ago }
      wake_at { Time.current }
      duration_seconds { 8.hours.to_i }
    end
  end
end
