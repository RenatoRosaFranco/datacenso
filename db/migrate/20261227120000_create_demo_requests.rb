class CreateDemoRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :demo_requests do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :company, null: false
      t.string :segment, null: false
      t.string :intent, null: false, default: "demo"
      t.string :locale, null: false, default: "pt-BR"
      t.text :message

      t.timestamps
    end

    add_index :demo_requests, :created_at
  end
end
