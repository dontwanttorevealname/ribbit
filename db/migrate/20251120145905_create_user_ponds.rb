class CreateUserPonds < ActiveRecord::Migration[8.1]
  def change
    create_table :user_ponds do |t|
      t.references :user, null: false, foreign_key: true
      t.references :pond, null: false, foreign_key: true
      t.string :role
      t.boolean :is_banned
      t.datetime :joined_at

      t.timestamps
    end
  end
end
