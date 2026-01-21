
class CreateServices < ActiveRecord::Migration[7.0]
  def change
    create_table :services do |t|
      t.string :name, null: false
      t.integer :due_date_minutes, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      
      t.timestamps
    end
    
    add_index :services, [:name, :price], unique: true
  end
end
