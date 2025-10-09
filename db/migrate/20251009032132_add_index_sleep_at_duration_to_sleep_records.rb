class AddIndexSleepAtDurationToSleepRecords < ActiveRecord::Migration[8.0]
  def change
    add_index :sleep_records,
      [ :user_id, :sleep_at, :duration_seconds ],
      order: { duration_seconds: :desc },
      where: "wake_at IS NOT NULL AND duration_seconds IS NOT NULL",
      name: "index_sleep_records_on_user_sleepat_duration"
  end
end
