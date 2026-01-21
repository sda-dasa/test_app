
class CreateClients < ActiveRecord::Migration[7.0]
  def change
    create_table :clients do |t|
      t.string :last_name, null: false
      t.string :first_name, null: false
      t.string :patronymic
      t.string :phone
      t.string :email
      t.string :telegram
      
      t.timestamps
    end
    
    add_index :clients, :phone, unique: true
    add_index :clients, :email, unique: true
    add_index :clients, :telegram, unique: true
  end
end

