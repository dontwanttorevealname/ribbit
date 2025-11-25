# Ribbit Documentation

## Table of Contents
1. [Overview](#overview)
2. [Technology Stack](#technology-stack)
3. [Core Features](#core-features)
4. [Authentication System](#authentication-system)
5. [Content Structure](#content-structure)
6. [Voting System](#voting-system)
7. [Moderation & Admin Tools](#moderation--admin-tools)
8. [Email System](#email-system)
9. [Background Jobs](#background-jobs)
10. [Search & Navigation](#search--navigation)
11. [Database Schema](#database-schema)
12. [Development Setup](#development-setup)
13. [Testing](#testing)

## Overview

Ribbit is a Reddit-like social platform built with Ruby on Rails where users can:
- Create and join communities (Ponds)
- Post content (Ripples) 
- Comment and vote on posts
- Earn karma through community engagement

### Key Terminology
- **Ponds** - Communities/subreddits (e.g., /p/music)
- **Ripples** - Posts within ponds
- **Karma** - User reputation points from upvotes

## Technology Stack

### Backend
- **Ruby 3.x** - Programming language
- **Rails 8.1.1** - Web framework
- **PostgreSQL** - Primary database
- **Redis** - Caching and background job queue

### Frontend
- **Bootstrap 5** - CSS framework
- **Stimulus.js** - JavaScript framework (part of Hotwire)
- **Turbo** - SPA-like navigation without full page reloads
- **ERB** - Template engine

### Key Gems
- **Devise** - Authentication and user management
- **Sidekiq** - Background job processing
- **Faker** - Test data generation
- **letter_opener** - Email preview in development
- **dotenv-rails** - Environment variable management

## Core Features

### 1. User System
```ruby
# app/models/user.rb
- Username-based login (email required for registration)
- Unique emails enforced at database level
- Profile pages at /u/username
- Karma tracking (post + comment karma)
- Bio and cake day (registration anniversary)
- Admin flag for moderators
```

### 2. Ponds (Communities)
```ruby
# app/models/pond.rb
- Unique pond names (/p/pondname)
- Categories for organization
- Rules and descriptions
- Member count tracking
- Creator/owner association
- Join/leave functionality
```

### 3. Ripples (Posts)
```ruby
# app/models/ripple.rb
- Title and content (markdown supported)
- Belongs to a pond
- Vote tracking (upvote_count, downvote_count)
- View count tracking
- Comments with nested replies
- Hot/New/Top sorting algorithms
```

### 4. Comments
```ruby
# app/models/comment.rb
- Nested comments (parent_id for replies)
- Soft deletion to preserve thread structure
- Voting system
- "Best" sorting (upvotes - downvotes)
- Maximum 3 levels of nesting in UI
```

## Authentication System

### Registration
- **Required fields**: Email, username, password
- **Real-time validation**: 
  - Email uniqueness check via `/users/check_email`
  - Username availability via `/users/check_username`
  - Password strength (minimum 6 characters)
- **Email verification**: Unique constraint at database level

### Login
- **Username + Password** only (no email required for login)
- **Real-time validation**: Shows if username exists before attempting login
- **Remember me** functionality via Devise

### Password Reset
```ruby
# app/models/password_reset_token.rb
- Email-based reset system
- 6-digit numeric codes
- 15-minute expiration
- Single-use tokens
- Delivered via Sidekiq background job
```

### Security Features
- CSRF protection
- Strong parameters
- Encrypted passwords (bcrypt via Devise)
- Session management
- Admin-only routes protection

## Content Structure

### Sorting Algorithms

#### Hot Algorithm
```ruby
# Balances score with time decay
(upvote_count - downvote_count) * (1.0 / (hours_old + 2))
```

#### Top
```ruby
# Pure score-based sorting
order('(upvote_count - downvote_count) DESC')
```

#### New
```ruby
# Chronological order
order(created_at: :desc)
```

### URL Structure
- `/` - Home feed
- `/ponds` - All communities
- `/p/pondname` - Specific pond
- `/ripples/123` - Individual post
- `/u/username` - User profile
- `/notifications` - User notifications
- `/admin/reports` - Admin dashboard

## Voting System

### Implementation
```ruby
# app/models/vote.rb
- Polymorphic association (voteable)
- Vote types: 1 (upvote), -1 (downvote)
- One vote per user per item
- Toggle behavior (click again to remove)
```

### Karma Calculation
- **Post Karma**: Sum of (upvotes - downvotes) on all user's posts
- **Comment Karma**: Sum of (upvotes - downvotes) on all user's comments
- **Total Karma**: Post karma + Comment karma

## Moderation & Admin Tools

### Report System
```ruby
# app/models/report.rb
- Polymorphic (can report posts or comments)
- Report reasons:
  - Spam
  - Harassment  
  - Misinformation
  - Inappropriate content
  - Hate speech
  - Breaks pond rules
  - Other (custom reason)
```

### Admin Dashboard
- `/admin/reports` - View and manage reports
- Resolve/dismiss reports
- Delete content with reason
- Notify users of actions taken
- View reporter identity

### Notifications
```ruby
# app/models/notification.rb
Types:
- post_deleted - Admin deleted your post
- comment_deleted - Admin deleted your comment
- report_resolved - Your report was reviewed
- report_received - Someone reported your content
```

### Deletion System
- **Soft deletion** for comments (preserves thread)
- **Hard deletion** for posts
- **Admin deletions** require reason
- **Automatic notifications** to affected users

## Email System

### Configuration
```ruby
# config/environments/development.rb
- SMTP via Gmail
- App passwords for authentication
- Environment variables via dotenv
```

### Email Types
1. **Password Reset Emails**
   - 6-digit code
   - HTML and text versions
   - 15-minute expiration
   - Sent via Sidekiq

### Email Templates
- `app/views/password_reset_mailer/` - Password reset templates
- Bootstrap-styled HTML emails
- Responsive design

## Background Jobs

### Sidekiq Configuration
```ruby
# config/initializers/sidekiq.rb
- Redis connection: localhost:6379/1
- Web UI mounted at /sidekiq
```

### Job Types
- `PasswordResetEmailJob` - Sends password reset emails
- Runs asynchronously
- Retry on failure
- Dead letter queue for failed jobs

### Monitoring
- **Sidekiq Web UI**: http://localhost:3000/sidekiq
- Real-time job processing stats
- Queue management
- Failed job inspection

## Search & Navigation

### Search Features
- Global search at `/search`
- Searches across:
  - Post titles and content
  - Pond names and descriptions  
  - Usernames
- Filter by type (posts, ponds, users)

### Navigation
- Top navigation bar with:
  - Home link
  - Ponds dropdown
  - Create post button (when logged in)
  - Notifications badge
  - User menu
- Pond sidebar with:
  - About section
  - Member count
  - Join/leave button
  - Rules
  - Create post button

## Database Schema

### Core Tables
```sql
users
- username (unique, indexed)
- email (unique, indexed)
- encrypted_password
- karma fields
- admin flag

ponds
- name (unique, indexed)
- description
- category
- rules
- created_by_user_id

ripples
- title
- content
- pond_id (indexed)
- user_id (indexed)
- vote counts
- view_count

comments
- content
- parent_id (for nesting)
- ripple_id
- user_id
- deleted flag

votes (polymorphic)
- voteable_type/id
- user_id
- vote_type (1 or -1)

reports (polymorphic)
- reporter_type/id
- reported_type/id
- reason
- status
```

### Indexes
- Unique indexes on emails and usernames
- Foreign key constraints
- Composite indexes for polymorphic associations

## Development Setup

### Prerequisites
```bash
# Required software
- Ruby 3.x
- Rails 8.1.1
- PostgreSQL
- Redis
- Node.js & Yarn
```

### Environment Variables
```bash
# .env file
GMAIL_USERNAME=your-email@gmail.com
GMAIL_PASSWORD=your-app-password
```

### Running the Application
```bash
# Install dependencies
bundle install
yarn install

# Setup database
rails db:create
rails db:migrate
rails db:seed  # Loads fake data

# Start everything
bin/dev  # Runs Rails, Sidekiq, and CSS watcher

# Or run separately
rails server
bundle exec sidekiq
yarn watch:css
```

### Development URLs
- Application: http://localhost:3000
- Sidekiq Dashboard: http://localhost:3000/sidekiq
- Letter Opener (emails): Opens automatically in development

## Testing

### Seed Data
```ruby
# db/seeds.rb
- Creates 100 users
- 20 ponds with categories
- 300 ripples with contextual content
- 1000 comments
- 3000 votes
- Admin user: owner/password123
```

### Test Accounts
- **Admin**: username: `owner`, password: `password123`
- **Regular users**: `user1` through `user100`, password: `password123`

### Manual Testing Checklist
- [ ] User registration with email validation
- [ ] Login with username/password
- [ ] Password reset via email
- [ ] Create/edit/delete posts
- [ ] Comment and nested replies
- [ ] Voting system
- [ ] Join/leave ponds
- [ ] Report content
- [ ] Admin report management
- [ ] Search functionality
- [ ] Notifications

## Production Considerations

### Required Services
- PostgreSQL database
- Redis server
- SMTP email service
- Background job processor (Sidekiq)

### Environment Variables
```bash
DATABASE_URL
REDIS_URL
RAILS_MASTER_KEY
GMAIL_USERNAME
GMAIL_PASSWORD
```

### Security Checklist
- [ ] SSL/TLS certificates
- [ ] Secure session secret
- [ ] CSRF protection enabled
- [ ] Strong Content Security Policy
- [ ] Rate limiting on authentication
- [ ] SQL injection protection (parameterized queries)
- [ ] XSS protection (sanitized output)

### Performance Optimizations
- Database query optimization (N+1 prevention)
- Redis caching for hot content
- CDN for static assets
- Image optimization
- Pagination for large datasets
- Database indexes on foreign keys and search fields

## Troubleshooting

### Common Issues

1. **Email not sending**
   - Check Redis is running: `redis-cli ping`
   - Check Sidekiq is running: `ps aux | grep sidekiq`
   - Verify Gmail app password is correct
   - Check logs: `tail -f log/sidekiq.log`

2. **SSL Certificate errors**
   - Development uses `openssl_verify_mode: 'none'`
   - Production needs proper certificates

3. **Database connection issues**
   - Check PostgreSQL is running: `brew services list`
   - Verify database.yml configuration
   - Run migrations: `rails db:migrate`

4. **Assets not loading**
   - Run: `yarn build:css`
   - Check Propshaft configuration
   - Clear cache: `rails tmp:clear`

## API Endpoints (Internal)

### AJAX Endpoints
- `GET /users/check_username` - Username availability
- `GET /users/check_email` - Email availability  
- `POST /users/validate_login` - Login validation
- `GET /ponds/check_name` - Pond name availability
- `POST /ripples/:id/vote` - Vote on post
- `POST /comments/:id/vote` - Vote on comment

## Future Enhancements

### Planned Features
- [ ] Private messaging system
- [ ] Pond moderators (not just creator)
- [ ] User blocking/muting
- [ ] Saved posts/comments
- [ ] User awards/badges
- [ ] Rich text editor for posts
- [ ] Image/video uploads
- [ ] Pond wikis
- [ ] Custom pond themes
- [ ] Mobile app API
- [ ] Real-time notifications (WebSockets)
- [ ] Advanced search with filters
- [ ] Trending topics
- [ ] User follow system
- [ ] Cross-posting between ponds