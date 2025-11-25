class CreatePonds < ActiveRecord::Migration[8.1]
  def change
    create_table :ponds do |t|
      t.string :name
      t.text :description
      t.integer :member_count
      t.string :category
      t.boolean :is_private
      t.boolean :is_nsfw
      t.references :created_by_user, null: true, foreign_key: { to_table: :users }

      t.timestamps
    end
    add_index :ponds, :name, unique: true
    add_index :ponds, :member_count
  end
end
