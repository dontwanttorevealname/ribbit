class MakeEmailOptionalInUsers < ActiveRecord::Migration[8.1]
  def change
    # Remove the NOT NULL constraint from email and remove uniqueness
    change_column_null :users, :email, true
    remove_index :users, :email if index_exists?(:users, :email)
    add_index :users, :email, unique: false
  end
end
