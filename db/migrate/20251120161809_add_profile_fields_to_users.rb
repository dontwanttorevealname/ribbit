class AddProfileFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :bio, :text
    add_column :users, :cake_day, :date
    
    # Set cake_day to created_at date for existing users
    reversible do |dir|
      dir.up do
        User.reset_column_information
        User.find_each do |user|
          user.update_column(:cake_day, user.created_at.to_date)
        end
      end
    end
  end
end
