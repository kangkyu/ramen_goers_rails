require "test_helper"

class SignInTest < ActionDispatch::IntegrationTest
  setup { OmniAuth.config.test_mode = true }

  teardown do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
    OmniAuth.config.test_mode = false
  end

  test "signs in with a password and out again" do
    log_in
    get my_visits_path
    assert_response :success
    delete logout_path
    get my_visits_path
    assert_redirected_to login_path
  end

  test "refuses a wrong password, and any password for a Google user" do
    [ [ "ann@example.com", "wrong" ], [ "bob@example.com", "" ], [ "bob@example.com", "secret1" ] ].each do |email, password|
      post login_path, params: { email: email, password: password }
      assert_redirected_to login_path
    end
  end

  test "signing up still needs a matching password of six characters" do
    [ [ "", "" ], [ "short", "short" ], [ "secret1", "secret2" ] ].each do |password, confirmation|
      assert_no_difference "User.count" do
        post sign_up_path, params: { user: { name: "C", email: "c@example.com", password: password, password_confirmation: confirmation } }
      end
      assert_response :unprocessable_entity
    end
    assert_difference "User.count" do
      post sign_up_path, params: { user: { name: "C", email: "c@example.com", password: "secret1", password_confirmation: "secret1" } }
    end
  end

  test "Google creates an account once, then reuses it" do
    assert_difference("User.count", 1) { 2.times { google_sign_in uid: "g-1", email: "new@example.com" } }
    get my_visits_path
    assert_response :success
  end

  test "Google does not take over a password account with the same email" do
    assert_no_difference("User.count") { google_sign_in uid: "g-2", email: "Ann@example.com" }
    assert_redirected_to login_path
    assert_nil users(:ann).reload.google_uid
  end

  test "Google without a verified email is refused" do
    assert_no_difference("User.count") { google_sign_in uid: "g-3", email: nil }
    assert_redirected_to login_path
  end

  private

  def google_sign_in(uid:, email:)
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2", uid: uid, info: { name: "New", email: email, image: "https://example.com/a.png" }
    )
    post "/auth/google_oauth2"
    follow_redirect!
  end
end
