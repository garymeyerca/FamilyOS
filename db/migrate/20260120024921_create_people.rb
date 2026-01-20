class CreatePeople < ActiveRecord::Migration[8.1]
  def change
    create_table :people do |t|
      t.references :household, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :role, null: false, default: 0
      t.string :pin_digest
      t.string :password_digest
      t.string :avatar_color, default: '#B45309'
      t.boolean :active, default: true

      t.timestamps
    end

    add_index :people, [:household_id, :name], unique: true
  end
end
