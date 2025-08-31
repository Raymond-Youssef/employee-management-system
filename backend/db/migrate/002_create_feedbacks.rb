class CreateFeedbacks < ActiveRecord::Migration[7.1]
  def change
    create_table :feedbacks do |t|
      t.text :content, null: false
      t.references :author, null: false, foreign_key: { to_table: :users }
      t.references :employee, null: false, foreign_key: { to_table: :users }
      
      t.timestamps
    end
    
    add_index :feedbacks, :created_at
  end
end