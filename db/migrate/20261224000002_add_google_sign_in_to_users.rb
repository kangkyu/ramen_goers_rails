class AddGoogleSignInToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :google_uid, :string
    add_column :users, :avatar_url, :string
    add_index :users, :google_uid, unique: true
    # People who sign in with Google have no password
    change_column_null :users, :password_digest, true
  end
end
