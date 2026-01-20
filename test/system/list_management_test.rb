require "application_system_test_case"

class ListManagementTest < ApplicationSystemTestCase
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

  test "parent creates homework list for child" do
    sign_in_as_parent

    click_link "Lists"
    click_link "New List"

    fill_in "Title", with: "Kid's Homework"
    select "Homework", from: "Type"
    select "Kid", from: "Assigned To"
    click_button "Create List"

    assert_text "List created"
    assert_text "Kid's Homework"
  end

  test "parent adds item with due date" do
    list = @household.lists.create!(title: "Homework", kind: :homework, owner: @child)

    sign_in_as_parent

    visit list_path(list)
    click_link "Add Item"

    fill_in "Title", with: "Math worksheet"
    fill_in "Due Date", with: Date.current.to_s
    click_button "Add Item"

    assert_text "Item added"
    assert_text "Math worksheet"
    assert_text "Due"
  end

  test "item appears on child's dashboard when due" do
    list = @household.lists.create!(title: "Homework", kind: :homework, owner: @child)
    list.items.create!(title: "Math worksheet", due_on: Date.current)

    sign_in_as_child

    assert_text "Math worksheet"
    assert_text "Due today"
  end

  test "parent can edit items" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    item = list.items.create!(title: "Old title")

    sign_in_as_parent

    visit list_path(list)
    click_link "Edit", match: :first

    fill_in "Title", with: "New title"
    click_button "Update Item"

    assert_text "Item updated"
    assert_text "New title"
  end

  test "parent can delete items" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    list.items.create!(title: "To be deleted")

    sign_in_as_parent

    visit list_path(list)
    accept_confirm do
      click_button "Remove"
    end

    assert_text "Item removed"
    assert_no_text "To be deleted"
  end

  private

  def sign_in_as_parent
    visit login_path
    fill_in "Name", with: "Mom"
    fill_in "Password", with: "password123"
    click_button "Sign In"
  end

  def sign_in_as_child
    visit child_pin_path(code: @household.invite_code, id: @child.id)
    fill_in "pin", with: "1234"
    click_button "Let's Go!"
  end
end
