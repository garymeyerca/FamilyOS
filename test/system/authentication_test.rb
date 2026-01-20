require "application_system_test_case"

class AuthenticationTest < ApplicationSystemTestCase
  setup do
    @household = Household.create!(name: "Test Family")
    @parent = @household.people.create!(
      name: "Mom",
      role: :parent,
      password: "password123"
    )
    @child = @household.people.create!(
      name: "Kid",
      role: :child,
      pin_digest: BCrypt::Password.create("1234")
    )
  end

  test "parent signs in with password" do
    visit login_path

    fill_in "Name", with: "Mom"
    fill_in "Password", with: "password123"
    click_button "Sign In"

    assert_text "Welcome back, Mom!"
    assert_text "Today's Overview"
  end

  test "parent sign in fails with wrong password" do
    visit login_path

    fill_in "Name", with: "Mom"
    fill_in "Password", with: "wrongpassword"
    click_button "Sign In"

    assert_text "Invalid name or password"
  end

  test "child signs in with PIN" do
    visit family_login_path(code: @household.invite_code)

    assert_text "Who's checking in?"
    click_link "Kid"

    assert_text "Hi, Kid!"
    fill_in "pin", with: "1234"
    click_button "Let's Go!"

    assert_text "Hi, Kid!"
  end

  test "child sign in fails with wrong PIN" do
    visit child_pin_path(code: @household.invite_code, id: @child.id)

    fill_in "pin", with: "9999"
    click_button "Let's Go!"

    assert_text "Wrong PIN"
  end

  test "sign out works" do
    visit login_path
    fill_in "Name", with: "Mom"
    fill_in "Password", with: "password123"
    click_button "Sign In"

    click_button "Sign Out"

    assert_text "You've been signed out"
    assert_current_path root_path
  end

  test "create new family" do
    visit signup_path

    fill_in "Family Name", with: "New Family"
    fill_in "Your Name", with: "Dad"
    fill_in "person[password]", with: "newpassword123"
    fill_in "Confirm Password", with: "newpassword123"
    click_button "Create Family"

    assert_text "Welcome to FamilyOS!"
    assert_text "Today's Overview"
  end
end
