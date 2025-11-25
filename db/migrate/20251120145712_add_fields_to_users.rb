class AddFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :username, :string
    add_index :users, :username, unique: true
    add_column :users, :description, :text
    add_column :users, :post_karma, :integer
    add_column :users, :comment_karma, :integer
  end
end
