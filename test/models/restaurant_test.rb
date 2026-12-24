require "test_helper"

class RestaurantTest < ActiveSupport::TestCase
  test "needs only a name and an address" do
    assert Restaurant.new(name: "New", address: "3 St").valid?
    assert_not Restaurant.new(name: " ", address: "3 St").valid?
    assert_not Restaurant.new(name: "New").valid?
  end

  test "accepts only http links" do
    Restaurant::LINKS.each do |field|
      restaurant = Restaurant.new(name: "New", address: "3 St")
      restaurant[field] = "https://example.com/a"
      assert restaurant.valid?, field
      [ "javascript:alert(1)", "data:text/html,x", "example.com", "https://", "http://a b" ].each do |bad|
        restaurant[field] = bad
        assert_not restaurant.valid?, "#{field} accepted #{bad}"
      end
    end
  end

  test "blank optional fields become nil" do
    restaurant = Restaurant.create!(name: "New", address: "3 St", website: " ", price_level: "")
    assert_nil restaurant.website
    assert_nil restaurant.price_level
  end

  test "refuses a restaurant that is already listed" do
    assert_not Restaurant.new(name: "IPPUDO", address: "1 ramen st").valid?
    assert restaurants(:ippudo).valid?, "existing ones stay editable"
  end

  test "reads hours one line per day" do
    restaurant = Restaurant.new(opening_hours_text: "Monday: 11-10\r\n\r\n Tuesday: Closed ")
    assert_equal [ "Monday: 11-10", "Tuesday: Closed" ], restaurant.opening_hours
  end

  test "by_visits counts visits and distinct visitors" do
    ranked = Restaurant.by_visits.to_a
    assert_equal [ restaurants(:ippudo) ], ranked
    assert_equal [ 3, 2 ], [ ranked.first.total_visits, ranked.first.unique_visitors ]
    assert_equal [ 3, 2 ], [ restaurants(:ippudo).total_visits, restaurants(:ippudo).unique_visitors ]
  end
end
