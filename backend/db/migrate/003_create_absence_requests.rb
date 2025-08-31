class CreateAbsenceRequests < ActiveRecord::Migration[7.1]
  def change
    create_table :absence_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.text :reason, null: false
      t.integer :status, default: 0
      
      t.timestamps
    end
    
    add_index :absence_requests, :start_date
    add_index :absence_requests, :status
  end
end