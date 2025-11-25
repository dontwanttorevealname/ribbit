class CreateViews < ActiveRecord::Migration[8.1]
  def change
    create_table :views do |t|
      t.references :user, null: false, foreign_key: true
      t.references :ripple, null: false, foreign_key: true

      t.timestamps
    end
    
    # Add unique index to ensure one view per user per ripple
    add_index :views, [:user_id, :ripple_id], unique: true
  end
end
