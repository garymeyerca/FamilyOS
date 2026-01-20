require "test_helper"

class PersonTest < ActiveSupport::TestCase
  setup do
    @household = Household.create!(name: "Test Family")
  end

  test "parent requires password" do
    person = @household.people.build(name: "Parent", role: :parent)
    assert_not person.valid?
    assert_includes person.errors[:password], "can't be blank"

    person.password = "password123"
    assert person.valid?
  end

  test "child does not require password" do
    person = @household.people.build(name: "Kid", role: :child)
    assert person.valid?
  end

  test "child can have PIN" do
    child = @household.people.create!(name: "Kid", role: :child)
    child.pin = "1234"
    child.save!

    assert child.has_pin?
    assert child.authenticate_pin("1234")
    assert_not child.authenticate_pin("9999")
  end

  test "can_manage_household? returns true for parent and caregiver" do
    parent = @household.people.create!(name: "Parent", role: :parent, password: "password")
    caregiver = @household.people.create!(name: "Caregiver", role: :caregiver, password: "password")
    child = @household.people.create!(name: "Kid", role: :child)

    assert parent.can_manage_household?
    assert caregiver.can_manage_household?
    assert_not child.can_manage_household?
  end

  test "initials returns first letters of name" do
    person = @household.people.create!(name: "John Smith", role: :child)
    assert_equal "JS", person.initials

    person2 = @household.people.create!(name: "Jane", role: :child)
    assert_equal "J", person2.initials
  end

  test "name must be unique within household" do
    @household.people.create!(name: "Kid", role: :child)
    duplicate = @household.people.build(name: "Kid", role: :child)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end
end
