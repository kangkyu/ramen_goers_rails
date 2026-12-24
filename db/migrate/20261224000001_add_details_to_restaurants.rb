class AddDetailsToRestaurants < ActiveRecord::Migration[8.1]
  def change
    change_table :restaurants, bulk: true do |t|
      t.string :phone
      t.string :website
      t.string :google_maps_url
      t.string :yelp_url
      t.string :price_level
      t.string :opening_hours, array: true, null: false, default: []
    end
  end
end
