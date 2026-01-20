require "test_helper"

class HouseholdTest < ActiveSupport::TestCase
  test "generates invite code on create" do
    household = Household.create!(name: "Test Family")
    assert_not_nil household.invite_code
    assert_equal 8, household.invite_code.length
  end

  test "invite code must be unique" do
    Household.create!(name: "Family 1", invite_code: "TESTCODE")
    duplicate = Household.new(name: "Family 2", invite_code: "TESTCODE")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:invite_code], "has already been taken"
  end

  test "parents returns only parent role people" do
    household = Household.create!(name: "Test Family")
    parent = household.people.create!(name: "Parent", role: :parent, password: "password")
    child = household.people.create!(name: "Kid", role: :child)

    assert_includes household.parents, parent
    assert_not_includes household.parents, child
  end

  test "children returns only child role people" do
    household = Household.create!(name: "Test Family")
    parent = household.people.create!(name: "Parent", role: :parent, password: "password")
    child = household.people.create!(name: "Kid", role: :child)

    assert_includes household.children, child
    assert_not_includes household.children, parent
  end
end
