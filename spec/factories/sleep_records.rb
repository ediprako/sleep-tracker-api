FactoryBot.define do
  factory :sleep_record do
    user { nil }
    sleep_at { "2025-10-08 14:10:09" }
    wake_at { "2025-10-08 14:10:09" }
    duration_seconds { 1 }
  end
end
