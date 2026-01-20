require "test_helper"

class AuthenticationFlowTest < ActionDispatch::IntegrationTest
  setup do
    @household = Household.create!(name: "Test Family")
    @parent = @household.people.create!(
      name: "Mom",
      role: :parent,
      password: "password123"
    )
    @child = @household.people.create!(
      name: "Kid",
      role: :child
    )
    @child.pin = "1234"
    @child.save!
  end

  test "parent can sign in with password" do
    get login_path
    assert_response :success

    post login_path, params: { name: "Mom", password: "password123" }
    assert_redirected_to dashboard_path
    follow_redirect!
    assert_response :success
    assert_match "Today's Overview", response.body
  end

  test "parent sign in fails with wrong password" do
    post login_path, params: { name: "Mom", password: "wrongpassword" }
    assert_response :unprocessable_entity
    assert_match "Invalid name or password", response.body
  end

  test "child can access family login page" do
    get family_login_path(code: @household.invite_code)
    assert_response :success
    assert_match "Kid", response.body
  end

  test "child can sign in with PIN" do
    post child_pin_path(code: @household.invite_code, id: @child.id), params: { pin: "1234" }
    assert_redirected_to dashboard_path
    follow_redirect!
    assert_response :success
    assert_match "Hi, Kid!", response.body
  end

  test "child sign in fails with wrong PIN" do
    post child_pin_path(code: @household.invite_code, id: @child.id), params: { pin: "9999" }
    assert_response :unprocessable_entity
    assert_match "Wrong PIN", response.body
  end

  test "invalid family code returns error" do
    get family_login_path(code: "INVALID")
    assert_redirected_to root_path
  end

  test "sign out clears session" do
    # Sign in first
    post login_path, params: { name: "Mom", password: "password123" }
    follow_redirect!

    # Sign out
    delete logout_path
    assert_redirected_to root_path

    # Can't access dashboard
    get dashboard_path
    assert_redirected_to login_path
  end

  test "create new family" do
    post signup_path, params: {
      household: { name: "New Family" },
      person: { name: "Dad", password: "newpassword", password_confirmation: "newpassword" }
    }
    assert_redirected_to dashboard_path

    assert Household.find_by(name: "New Family")
    assert Person.find_by(name: "Dad")
  end
end
