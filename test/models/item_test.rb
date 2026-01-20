require "test_helper"

class ItemTest < ActiveSupport::TestCase
  setup do
    @household = Household.create!(name: "Test Family")
    @child = @household.people.create!(name: "Kid", role: :child)
  end

  test "homework item is due today when due_on is today or earlier" do
    list = @household.lists.create!(title: "Homework", kind: :homework, owner: @child)

    item_due_today = list.items.create!(title: "Due today", due_on: Date.current)
    item_due_yesterday = list.items.create!(title: "Due yesterday", due_on: Date.current - 1.day)
    item_due_tomorrow = list.items.create!(title: "Due tomorrow", due_on: Date.current + 1.day)
    item_no_due = list.items.create!(title: "No due date")

    assert item_due_today.due_today?
    assert item_due_yesterday.due_today?
    assert_not item_due_tomorrow.due_today?
    assert_not item_no_due.due_today?
  end

  test "daily chore is due every day" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    item = list.items.create!(title: "Daily chore", schedule_rule: { type: "daily" })

    assert item.due_today?(Date.new(2026, 1, 19)) # Monday
    assert item.due_today?(Date.new(2026, 1, 20)) # Tuesday
    assert item.due_today?(Date.new(2026, 1, 21)) # Wednesday
  end

  test "weekly chore is only due on scheduled days" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    # Monday (1), Wednesday (3), Friday (5)
    item = list.items.create!(title: "Weekly chore", schedule_rule: { type: "weekly", days: [1, 3, 5] })

    assert item.due_today?(Date.new(2026, 1, 19))     # Monday - due
    assert_not item.due_today?(Date.new(2026, 1, 20)) # Tuesday - not due
    assert item.due_today?(Date.new(2026, 1, 21))     # Wednesday - due
    assert_not item.due_today?(Date.new(2026, 1, 22)) # Thursday - not due
    assert item.due_today?(Date.new(2026, 1, 23))     # Friday - due
    assert_not item.due_today?(Date.new(2026, 1, 24)) # Saturday - not due
  end

  test "routine item is always due" do
    list = @household.lists.create!(title: "Morning Routine", kind: :routine, owner: @child)
    item = list.items.create!(title: "Brush teeth")

    assert item.due_today?(Date.new(2026, 1, 19))
    assert item.due_today?(Date.new(2026, 1, 20))
  end

  test "chore without schedule rule is due every day" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    item = list.items.create!(title: "No schedule")

    assert item.due_today?
  end

  test "done_on? returns true when check exists for date" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    item = list.items.create!(title: "Chore")

    assert_not item.done_on?(Date.current)

    item.checks.create!(done_on: Date.current, done_by: @child)

    assert item.done_on?(Date.current)
  end

  test "needs_verification? when requires_verification and not verified" do
    list = @household.lists.create!(title: "Chores", kind: :chore, owner: @child)
    item = list.items.create!(title: "Chore", requires_verification: true)

    assert_not item.needs_verification? # No check yet

    item.checks.create!(done_on: Date.current, done_by: @child)

    assert item.needs_verification? # Check exists, not verified

    parent = @household.people.create!(name: "Parent", role: :parent, password: "password")
    item.check_for(Date.current).verify!(parent)

    assert_not item.needs_verification? # Now verified
  end
end
