require "test_helper"

class RestaurantsTest < ActionDispatch::IntegrationTest
  test "everyone can browse, but not add or edit" do
    [ root_path, rankings_path, restaurant_path(restaurants(:ippudo)), login_path, sign_up_path ].each do |path|
      get path
      assert_response :success, path
    end
    [ new_restaurant_path, edit_restaurant_path(restaurants(:ippudo)), my_visits_path ].each do |path|
      get path
      assert_redirected_to login_path
    end
    assert_no_difference "Restaurant.count" do
      post restaurants_path, params: { restaurant: { name: "New", address: "3 St" } }
    end
    patch restaurant_path(restaurants(:ippudo)), params: { restaurant: { name: "Hacked" } }
    assert_equal "Ippudo", restaurants(:ippudo).reload.name
  end

  test "shows details and check-in stats" do
    get restaurant_path(restaurants(:ippudo))
    assert_select "p", /3 check-ins by 2 ramen goers · last on December 10, 2026/
    assert_select "p", /Price: \$\$/
    assert_select "li", "Monday: Closed"

    assert_select "a[href='https://ippudo.example.com'][rel='noopener noreferrer']", "Website"
    assert_select "a[href='https://www.yelp.com/biz/ippudo']", /View on Yelp/

    get restaurant_path(restaurants(:saimi))
    assert_select "p", /No check-ins yet/
  end

  test "any signed-in user can add and edit" do
    log_in
    get new_restaurant_path
    assert_response :success
    post restaurants_path, params: { restaurant: { name: "New", address: "3 St", opening_hours_text: "Monday: Closed" } }
    restaurant = Restaurant.find_by!(name: "New")
    assert_redirected_to restaurant

    get edit_restaurant_path(restaurant)
    assert_select "textarea", /Monday: Closed/
    patch restaurant_path(restaurant), params: { restaurant: { cuisine: "Miso", opening_hours_text: "" } }
    assert_equal [ "Miso", [] ], [ restaurant.reload.cuisine, restaurant.opening_hours ]
  end

  test "shows what is wrong with an invalid restaurant" do
    log_in
    post restaurants_path, params: { restaurant: { name: "New", address: "3 St", website: "javascript:alert(1)" } }
    assert_response :unprocessable_entity
    assert_select "[role=alert] li", /Website must be a link/
  end

  test "checking in records a visit now, for the signed-in user" do
    log_in
    assert_difference -> { users(:ann).visits.count } do
      post restaurant_visits_path(restaurants(:saimi)), params: { visit: { notes: "Great broth" } }
    end
    visit = users(:ann).visits.find_by!(notes: "Great broth")
    assert_in_delta Time.current, visit.visit_date, 5
    get my_visits_path
    assert_select "h3 a", "Menya Saimi"
  end
end
