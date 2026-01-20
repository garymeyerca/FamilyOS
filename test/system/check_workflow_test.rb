require "application_system_test_case"

class CheckWorkflowTest < ApplicationSystemTestCase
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

    @chore_list = @household.lists.create!(
      title: "Kid's Chores",
      kind: :chore,
      owner: @child
    )

    @daily_chore = @chore_list.items.create!(
      title: "Make bed",
      schedule_rule: { type: "daily" }
    )

    @weekly_chore = @chore_list.items.create!(
      title: "Take out trash",
      schedule_rule: { type: "weekly", days: [1, 3, 5] } # Mon, Wed, Fri
    )

    @verification_chore = @chore_list.items.create!(
      title: "Clean room",
      requires_verification: true
    )
  end

  test "child marks item done" do
    sign_in_as_child(@child)

    assert_text "Make bed"
    within(".item-card", text: "Make bed") do
      click_button "Done!"
    end

    assert_text "Done!"
    # Item should now show as completed
    assert_selector ".item-card-done", text: "Make bed"
  end

  test "parent verifies completed item" do
    # Child completes item
    sign_in_as_child(@child)
    within(".item-card", text: "Clean room") do
      click_button "Done!"
    end

    click_button "Sign Out"

    # Parent signs in and verifies
    sign_in_as_parent(@parent)

    assert_text "Needs Verification"
    assert_text "Clean room"

    click_button "Verify"

    assert_text "Verified!"
    assert_no_text "Needs Verification"
  end

  test "weekly schedule shows on correct days" do
    # This test verifies the schedule derivation logic
    # by checking that weekly items only appear on scheduled days

    # Monday (wday = 1) - should show
    travel_to Date.new(2026, 1, 19) do # A Monday
      sign_in_as_child(@child)
      assert_text "Take out trash"
    end

    click_button "Sign Out"

    # Tuesday (wday = 2) - should not show
    travel_to Date.new(2026, 1, 20) do # A Tuesday
      sign_in_as_child(@child)
      assert_no_text "Take out trash"
    end
  end

  private

  def sign_in_as_parent(parent)
    visit login_path
    fill_in "Name", with: parent.name
    fill_in "Password", with: "password123"
    click_button "Sign In"
  end

  def sign_in_as_child(child)
    visit child_pin_path(code: child.household.invite_code, id: child.id)
    fill_in "pin", with: "1234"
    click_button "Let's Go!"
  end
end
