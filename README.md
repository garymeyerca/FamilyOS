# FamilyOS

A family task management app designed for households with children. Parents create chores, homework assignments, and routines; kids check them off with big touch-friendly buttons.

Built with **vanilla Rails 8.1** - no complex abstractions, no JavaScript frameworks, no background jobs.

## Features

- **Dual Authentication**: Parents sign in with passwords, kids sign in with PINs
- **Schedule Derivation**: Tasks compute their due status on read (no background jobs)
- **Mobile-First Design**: 64px touch targets for child-friendly interfaces
- **Verification Workflow**: Parents can require sign-off on completed tasks
- **Family Codes**: Kids find their family with a simple 8-character code

## Quick Start

```bash
# Clone and setup
git clone https://github.com/garymeyerca/FamilyOS.git
cd FamilyOS

# Install dependencies
bundle install

# Setup database with demo data
bin/rails db:migrate db:seed

# Start the server
bin/dev
```

Visit http://localhost:3000

### Demo Credentials

| User | Login | Credential |
|------|-------|------------|
| Sarah (parent) | http://localhost:3000/login | password: `password` |
| Mike (parent) | http://localhost:3000/login | password: `password` |
| Emma (child) | http://localhost:3000/family/DEMO1234 | PIN: `1234` |
| Jack (child) | http://localhost:3000/family/DEMO1234 | PIN: `5678` |

## Architecture

### Philosophy

FamilyOS v2 is a deliberate simplification. Instead of 20 models with ViewComponent, Pundit, Stimulus, and background jobs, we have:

- **5 core models** (+ Session)
- **Plain ERB partials** (no ViewComponent)
- **Controller-based authorization** (no Pundit)
- **No JavaScript required** (works without Stimulus)
- **Schedule derivation** (no background jobs)

### Database Schema

```
┌─────────────┐       ┌─────────────┐       ┌─────────────┐
│  Household  │───────│   Person    │───────│   Session   │
│─────────────│  1:N  │─────────────│  1:N  │─────────────│
│ name        │       │ name        │       │ token       │
│ invite_code │       │ role        │       │ expires_at  │
└─────────────┘       │ pin_digest  │       └─────────────┘
       │              │ password_dig│
       │              │ avatar_color│
       │              └─────────────┘
       │ 1:N                │ owner (optional)
       ▼                    ▼
┌─────────────┐       ┌─────────────┐       ┌─────────────┐
│    List     │───────│    Item     │───────│    Check    │
│─────────────│  1:N  │─────────────│  1:N  │─────────────│
│ title       │       │ title       │       │ done_on     │
│ kind        │       │ due_on      │       │ done_by     │
│ routine_time│       │ schedule_rule│      │ verified_by │
└─────────────┘       │ requires_   │       └─────────────┘
                      │ verification│
                      └─────────────┘
```

### Models

| Model | Purpose |
|-------|---------|
| `Household` | Family unit with auto-generated invite code |
| `Person` | Unified user (parent/caregiver/child) with dual auth |
| `List` | Container for items (homework, chore, or routine) |
| `Item` | Individual task with schedule rules |
| `Check` | Completion record with optional verification |
| `Session` | Token-based authentication |

### Schedule Derivation

Instead of generating daily tasks with background jobs, items define their schedule and compute due status on read:

```ruby
# Item model
def due_today?(date = Date.current)
  case list.kind
  when 'homework' then due_on.present? && due_on <= date
  when 'chore' then scheduled_for?(date)
  when 'routine' then true
  end
end

def scheduled_for?(date)
  return true if schedule_rule.blank?
  rule = schedule_rule.with_indifferent_access
  case rule[:type]
  when 'daily' then true
  when 'weekly' then rule[:days].include?(date.wday)
  end
end
```

Schedule rules are stored as JSON:
- Daily: `{"type": "daily"}`
- Weekly (Mon/Wed/Fri): `{"type": "weekly", "days": [1, 3, 5]}`

## Authentication

### Adult Flow
1. Visit `/login`
2. Enter name and password
3. Redirected to parent dashboard

### Child Flow
1. Visit `/family/DEMO1234` (family code)
2. Select your avatar
3. Enter 4-6 digit PIN
4. Redirected to child dashboard

### Implementation

Authentication uses token-based sessions stored in the `sessions` table:

```ruby
# ApplicationController
def sign_in(person)
  auth_session = person.sessions.create!(
    ip_address: request.remote_ip,
    user_agent: request.user_agent
  )
  session[:session_token] = auth_session.token
end
```

## User Roles

| Role | Can Do | Auth Method |
|------|--------|-------------|
| `parent` | Everything | Password |
| `caregiver` | Manage lists/items, verify | Password |
| `child` | View tasks, mark done | PIN |

## Routes

```
Root & Auth
  GET    /                        Home page
  GET    /login                   Adult login form
  POST   /login                   Adult login
  DELETE /logout                  Sign out
  GET    /family/:code            Child family selection
  GET    /family/:code/child/:id  Child PIN form
  POST   /family/:code/child/:id  Child PIN auth
  GET    /signup                  New family form
  POST   /signup                  Create family

Dashboard
  GET    /dashboard               Role-based dashboard

Lists & Items
  GET    /lists                   All lists
  GET    /lists/:id               Show list with items
  POST   /lists                   Create list
  PATCH  /lists/:id               Update list
  DELETE /lists/:id               Delete list
  POST   /lists/:id/items         Create item
  PATCH  /lists/:id/items/:id     Update item
  DELETE /lists/:id/items/:id     Delete item

Checks
  POST   /lists/:l/items/:i/checks        Mark done
  DELETE /lists/:l/items/:i/checks/:id    Undo (parent only)
  PATCH  /lists/:l/items/:i/checks/:id/verify  Verify

People
  GET    /people                  Family members
  POST   /people                  Add member
  PATCH  /people/:id              Update member
  DELETE /people/:id              Deactivate member
```

## Design System

FamilyOS uses a warm, sophisticated aesthetic - not juvenile or cartoonish.

### Colors
- **Background**: `#FAFAF9` (Stone-50)
- **Surface**: `#FFFFFF` (White)
- **Text**: `#1C1917` (Stone-900)
- **Accent**: `#B45309` (Amber-700)

### Typography
- **Headlines**: Instrument Serif
- **Body**: Inter

### Touch Targets
- Parent views: 48px minimum
- Child views: 64px minimum

### Key CSS Classes
```css
.btn-primary     /* Dark stone button */
.btn-accent      /* Amber button */
.btn-lg          /* 64px height for kids */
.card            /* White card with border */
.item-card       /* Task card */
.item-card-done  /* Green when complete */
.auth-page       /* Centered auth layout */
.avatar          /* Colored initials circle */
```

See `theme.md` for complete design documentation.

## Testing

```bash
# Run all tests
bin/rails test

# Run model tests
bin/rails test test/models

# Run integration tests
bin/rails test test/integration

# Run system tests (requires Chrome)
bin/rails test:system
```

### Test Coverage

| Area | Tests |
|------|-------|
| Item schedule derivation | 7 tests |
| Person authentication | 5 tests |
| Household management | 4 tests |
| Auth flows | 8 tests |
| Check workflow | 5 tests |

## Development

### Requirements
- Ruby 3.4+
- Rails 8.1+
- SQLite (development) or PostgreSQL (production)

### File Structure
```
app/
├── controllers/
│   ├── application_controller.rb  # Auth helpers
│   ├── sessions_controller.rb     # Dual login
│   ├── dashboards_controller.rb   # Role-based views
│   ├── checks_controller.rb       # Done/verify/undo
│   └── ...
├── models/
│   ├── person.rb                  # Dual auth (PIN + password)
│   ├── item.rb                    # Schedule derivation
│   └── ...
└── views/
    ├── dashboards/
    │   ├── parent_dashboard.html.erb
    │   └── child_dashboard.html.erb
    ├── sessions/
    │   ├── new.html.erb           # Adult login
    │   ├── family.html.erb        # Child selection
    │   └── pin.html.erb           # PIN entry
    └── ...
```

### Adding a New Schedule Type

1. Add the type to `Item#scheduled_for?`:
```ruby
def scheduled_for?(date)
  case rule[:type]
  when 'daily' then true
  when 'weekly' then rule[:days].include?(date.wday)
  when 'monthly' then rule[:days].include?(date.day)  # New!
  end
end
```

2. Update the item form to allow selecting the new type.

## Deployment

FamilyOS includes Kamal configuration for deployment:

```bash
# Setup secrets
cp .kamal/secrets.example .kamal/secrets
# Edit .kamal/secrets with your values

# Deploy
bin/kamal deploy
```

For production, configure PostgreSQL in `config/database.yml` and set `FAMILY_OS_V2_DATABASE_PASSWORD`.

## What's NOT Included (By Design)

| Removed | Replacement |
|---------|-------------|
| ViewComponent | Plain ERB partials |
| Pundit policies | Controller methods |
| Stimulus controllers | Works without JS |
| Background jobs | Schedule derivation |
| Separate User/Child models | Unified Person |
| Daily task generation | Items define schedules |

## License

MIT

## Contributing

1. Fork it
2. Create your feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes (`git commit -am 'Add my feature'`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Create a Pull Request
