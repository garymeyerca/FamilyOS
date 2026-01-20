class CreateChecks < ActiveRecord::Migration[8.1]
  def change
    create_table :checks do |t|
      t.references :item, null: false, foreign_key: true
      t.date :done_on, null: false
      t.datetime :done_at, null: false
      t.references :done_by, null: false, foreign_key: { to_table: :people }
      t.references :verified_by, foreign_key: { to_table: :people }, null: true
      t.text :comment

      t.timestamps
    end

    add_index :checks, [:item_id, :done_on], unique: true
  end
end
