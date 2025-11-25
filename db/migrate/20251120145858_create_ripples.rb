class CreateRipples < ActiveRecord::Migration[8.1]
  def change
    create_table :ripples do |t|
      t.string :title
      t.string :summary
      t.text :content
      t.references :user, null: false, foreign_key: true
      t.references :pond, null: false, foreign_key: true
      t.integer :view_count
      t.integer :upvote_count
      t.integer :downvote_count
      t.integer :comment_count
      t.boolean :is_pinned
      t.boolean :is_locked

      t.timestamps
    end
  end
end
