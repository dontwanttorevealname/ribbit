class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.text :content
      t.references :user, null: false, foreign_key: true
      t.references :ripple, null: false, foreign_key: true
      t.references :parent, null: true, foreign_key: { to_table: :comments }
      t.integer :upvote_count
      t.integer :downvote_count
      t.boolean :is_deleted

      t.timestamps
    end
  end
end
