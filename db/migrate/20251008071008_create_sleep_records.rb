class CreateSleepRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :sleep_records, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.datetime :sleep_at
      t.datetime :wake_at
      t.integer :duration_seconds

      t.timestamps
    end
  end
end
