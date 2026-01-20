require "test_helper"

class CheckWorkflowIntegrationTest < ActionDispatch::IntegrationTest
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

    @chore_list = @household.lists.create!(
      title: "Kid's Chores",
      kind: :chore,
      owner: @child
    )

    @daily_chore = @chore_list.items.create!(
      title: "Make bed",
      schedule_rule: { type: "daily" }
    )

    @verification_chore = @chore_list.items.create!(
      title: "Clean room",
      requires_verification: true
    )
  end

  test "child can mark item done" do
    sign_in_as_child

    assert_difference "Check.count", 1 do
      post list_item_checks_path(@chore_list, @daily_chore)
    end

    assert_redirected_to dashboard_path
    assert @daily_chore.done_on?(Date.current)
  end

  test "parent can verify completed item" do
    # Child completes item
    sign_in_as_child
    post list_item_checks_path(@chore_list, @verification_chore)

    check = @verification_chore.check_for(Date.current)
    assert_not check.verified?

    sign_out_and_sign_in_as_parent

    patch verify_list_item_check_path(@chore_list, @verification_chore, check)
    assert_redirected_to dashboard_path

    check.reload
    assert check.verified?
    assert_equal @parent, check.verified_by
  end

  test "parent can undo completed item" do
    sign_in_as_child
    post list_item_checks_path(@chore_list, @daily_chore)

    check = @daily_chore.check_for(Date.current)
    sign_out_and_sign_in_as_parent

    assert_difference "Check.count", -1 do
      delete list_item_check_path(@chore_list, @daily_chore, check)
    end
  end

  test "child cannot undo completed item" do
    sign_in_as_child
    post list_item_checks_path(@chore_list, @daily_chore)

    check = @daily_chore.check_for(Date.current)

    assert_no_difference "Check.count" do
      delete list_item_check_path(@chore_list, @daily_chore, check)
    end
  end

  private

  def sign_in_as_child
    post child_pin_path(code: @household.invite_code, id: @child.id), params: { pin: "1234" }
  end

  def sign_out_and_sign_in_as_parent
    delete logout_path
    post login_path, params: { name: "Mom", password: "password123" }
  end
end
