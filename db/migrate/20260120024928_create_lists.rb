class CreateLists < ActiveRecord::Migration[8.1]
  def change
    create_table :lists do |t|
      t.references :household, null: false, foreign_key: true
      t.integer :kind, null: false, default: 0
      t.string :title, null: false
      t.references :owner, foreign_key: { to_table: :people }, null: true
      t.string :routine_time

      t.timestamps
    end

    add_index :lists, [:household_id, :kind]
  end
end
