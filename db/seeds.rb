# Demo household for FamilyOS
puts "Creating demo household..."

household = Household.find_or_create_by!(name: "Demo Family") do |h|
  h.invite_code = "DEMO1234"
end

puts "  Family code: #{household.invite_code}"

# Parents
mom = household.people.find_or_create_by!(name: "Sarah") do |p|
  p.role = :parent
  p.password = "password"
  p.avatar_color = "#B45309" # Amber
end
puts "  Created parent: Sarah (password: 'password')"

dad = household.people.find_or_create_by!(name: "Mike") do |p|
  p.role = :parent
  p.password = "password"
  p.avatar_color = "#1D4ED8" # Blue
end
puts "  Created parent: Mike (password: 'password')"

# Children
emma = household.people.find_or_create_by!(name: "Emma") do |p|
  p.role = :child
  p.avatar_color = "#7C3AED" # Purple
  p.pin = "1234"
end
puts "  Created child: Emma (PIN: 1234)"

jack = household.people.find_or_create_by!(name: "Jack") do |p|
  p.role = :child
  p.avatar_color = "#15803D" # Green
  p.pin = "5678"
end
puts "  Created child: Jack (PIN: 5678)"

# Lists for Emma
emma_chores = household.lists.find_or_create_by!(title: "Emma's Chores", kind: :chore, owner: emma)
emma_homework = household.lists.find_or_create_by!(title: "Emma's Homework", kind: :homework, owner: emma)
emma_routine = household.lists.find_or_create_by!(title: "Emma's Morning Routine", kind: :routine, owner: emma, routine_time: "morning")

# Lists for Jack
jack_chores = household.lists.find_or_create_by!(title: "Jack's Chores", kind: :chore, owner: jack)
jack_homework = household.lists.find_or_create_by!(title: "Jack's Homework", kind: :homework, owner: jack)
jack_routine = household.lists.find_or_create_by!(title: "Jack's Bedtime Routine", kind: :routine, owner: jack, routine_time: "bedtime")

# Household chores (for everyone)
household_chores = household.lists.find_or_create_by!(title: "Household Chores", kind: :chore, owner: nil)

puts "  Created lists"

# Emma's chores
emma_chores.items.find_or_create_by!(title: "Make bed") do |i|
  i.schedule_rule = { type: "daily" }
end

emma_chores.items.find_or_create_by!(title: "Clean room") do |i|
  i.schedule_rule = { type: "weekly", days: [6] } # Saturday
  i.requires_verification = true
end

emma_chores.items.find_or_create_by!(title: "Feed the cat") do |i|
  i.schedule_rule = { type: "daily" }
end

# Emma's homework
emma_homework.items.find_or_create_by!(title: "Math worksheet Chapter 5") do |i|
  i.due_on = Date.current + 2.days
  i.notes = "Pages 45-47"
end

emma_homework.items.find_or_create_by!(title: "Read 30 minutes") do |i|
  i.due_on = Date.current
end

# Emma's morning routine
emma_routine.items.find_or_create_by!(title: "Brush teeth")
emma_routine.items.find_or_create_by!(title: "Get dressed")
emma_routine.items.find_or_create_by!(title: "Eat breakfast")
emma_routine.items.find_or_create_by!(title: "Pack backpack")

# Jack's chores
jack_chores.items.find_or_create_by!(title: "Put toys away") do |i|
  i.schedule_rule = { type: "daily" }
end

jack_chores.items.find_or_create_by!(title: "Take out trash") do |i|
  i.schedule_rule = { type: "weekly", days: [1, 4] } # Monday, Thursday
  i.requires_verification = true
end

# Jack's homework
jack_homework.items.find_or_create_by!(title: "Spelling words practice") do |i|
  i.due_on = Date.current + 1.day
end

# Jack's bedtime routine
jack_routine.items.find_or_create_by!(title: "Brush teeth")
jack_routine.items.find_or_create_by!(title: "Put on pajamas")
jack_routine.items.find_or_create_by!(title: "Read a story")

# Household chores
household_chores.items.find_or_create_by!(title: "Set the table") do |i|
  i.schedule_rule = { type: "daily" }
end

household_chores.items.find_or_create_by!(title: "Clear the table") do |i|
  i.schedule_rule = { type: "daily" }
end

puts "  Created items"

# Create some checks for today to show progress
today = Date.current

# Emma completed some items today
emma_routine.items.find_by(title: "Brush teeth")&.checks&.find_or_create_by!(done_on: today) do |c|
  c.done_by = emma
end

emma_routine.items.find_by(title: "Get dressed")&.checks&.find_or_create_by!(done_on: today) do |c|
  c.done_by = emma
end

emma_chores.items.find_by(title: "Make bed")&.checks&.find_or_create_by!(done_on: today) do |c|
  c.done_by = emma
end

puts "  Created some completed checks for today"

puts ""
puts "Demo data created successfully!"
puts ""
puts "Login credentials:"
puts "  Parents: Sarah or Mike / password"
puts "  Children: Use family code DEMO1234, then:"
puts "    Emma: PIN 1234"
puts "    Jack: PIN 5678"
