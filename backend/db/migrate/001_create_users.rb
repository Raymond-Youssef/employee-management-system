class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :role, default: 'employee'
      t.string :department
      t.string :position
      t.string :phone
      t.text :address
      t.decimal :salary, precision: 10, scale: 2
      t.date :hire_date
      t.references :manager, foreign_key: { to_table: :users }
      
      t.timestamps
    end
    
    add_index :users, :email, unique: true
  end
end