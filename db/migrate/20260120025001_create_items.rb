class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.references :list, null: false, foreign_key: true
      t.string :title, null: false
      t.text :notes
      t.date :due_on
      t.integer :estimate_bucket
      t.integer :position, default: 0
      t.boolean :requires_verification, default: false
      t.json :schedule_rule
      t.integer :status, default: 0

      t.timestamps
    end

    add_index :items, [:list_id, :position]
  end
end
