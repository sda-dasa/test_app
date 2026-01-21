
class CreateOrders < ActiveRecord::Migration[7.0]
  def change
    create_table :orders do |t|
      t.references :client, null: false, foreign_key: true
      t.references :service, null: false, foreign_key: true
      t.datetime :application_date, null: false
      
      t.timestamps
    end
    
    add_index :orders, [:client_id, :service_id, :application_date], unique: true, name: 'index_orders_on_client_service_date'
  end
end