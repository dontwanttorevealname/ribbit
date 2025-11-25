# Seed script for Ribbit - generates realistic fake data
# Can be run multiple times - clears existing data first

require 'faker'

puts "🧹 Clearing existing data..."
Report.destroy_all
Notification.destroy_all  
View.destroy_all
Vote.destroy_all
Comment.destroy_all
Ripple.destroy_all
UserPond.destroy_all
Pond.destroy_all
User.destroy_all

puts "✨ Creating users..."

# Create admin user
admin = User.create!(
  username: "admin",
  email: "admin@ribbit.com", 
  password: "password123",
  password_confirmation: "password123",
  is_admin: true,
  description: "Ribbit Administrator",
  bio: "I help keep Ribbit running smoothly. Feel free to reach out if you need assistance!"
)

# Create regular users with varied characteristics
users = []
30.times do |i|
  username = Faker::Internet.unique.username(specifier: 3..20, separators: ['_'])
  user = User.create!(
    username: username,
    email: Faker::Internet.unique.email,
    password: "password123",
    password_confirmation: "password123",
    description: Faker::Lorem.sentence(word_count: 10),
    bio: Faker::Lorem.paragraph(sentence_count: 3),
    cake_day: Faker::Date.between(from: 2.years.ago, to: Date.today)
  )
  users << user
  print "."
end
puts " Created #{users.count} users!"

puts "🏊 Creating ponds (communities)..."

# Define ponds with contextual data for realistic content generation
pond_configs = [
  {
    name: "technology",
    description: "Latest tech news, gadgets, and discussions about the digital world",
    topics: ["AI", "smartphones", "laptops", "programming", "cybersecurity", "VR/AR", "blockchain", "cloud computing"]
  },
  {
    name: "gaming", 
    description: "Everything gaming: PC, console, mobile, retro, and tabletop",
    topics: ["PC builds", "game reviews", "esports", "Steam Deck", "PlayStation", "Xbox", "Nintendo", "indie games"]
  },
  {
    name: "music",
    description: "Share and discover music, discuss artists, albums, and concerts", 
    topics: ["new albums", "concerts", "vinyl collecting", "music production", "guitar", "hip-hop", "rock", "electronic"]
  },
  {
    name: "cooking",
    description: "Recipes, cooking tips, and culinary adventures",
    topics: ["recipes", "meal prep", "baking", "vegetarian", "BBQ", "kitchen gadgets", "restaurant reviews", "food photography"]
  },
  {
    name: "fitness",
    description: "Workouts, nutrition, and healthy lifestyle discussions",
    topics: ["gym routines", "running", "yoga", "nutrition", "weight loss", "muscle building", "home workouts", "supplements"]
  },
  {
    name: "movies",
    description: "Movie discussions, reviews, and recommendations",
    topics: ["new releases", "classic films", "Marvel", "horror movies", "film festivals", "directors", "cinematography", "movie theories"]
  },
  {
    name: "books",
    description: "Book recommendations, reviews, and literary discussions",
    topics: ["fantasy", "sci-fi", "mystery", "book clubs", "audiobooks", "writing tips", "author AMAs", "reading challenges"]
  },
  {
    name: "science",
    description: "Scientific discoveries, research, and educational content",
    topics: ["space", "physics", "biology", "climate change", "medical breakthroughs", "archaeology", "chemistry", "psychology"]
  },
  {
    name: "travel",
    description: "Travel tips, destination guides, and adventure stories",
    topics: ["backpacking", "budget travel", "luxury resorts", "travel photography", "solo travel", "road trips", "flight deals", "travel gear"]
  },
  {
    name: "diy",
    description: "Do-it-yourself projects, crafts, and home improvement",
    topics: ["woodworking", "home renovation", "3D printing", "electronics", "gardening", "upcycling", "tools", "workshop setup"]
  }
]

ponds = []
pond_configs.each do |config|
  pond = Pond.create!(
    name: config[:name],
    description: config[:description],
    rules: "1. Be respectful\n2. No spam\n3. Stay on topic\n4. Follow Ribbit's site-wide rules",
    created_by_user_id: users.sample.id
  )
  ponds << { pond: pond, topics: config[:topics] }
  
  # Add members to pond (10-25 users per pond)
  users.sample(rand(10..25)).each do |user|
    UserPond.create!(user: user, pond: pond)
  end
  print "."
end
puts " Created #{ponds.count} ponds!"

puts "📝 Creating contextual posts..."

# Helper method to generate contextual post content
def generate_post_content(pond_name, topics)
  topic = topics.sample
  
  case pond_name
  when "technology"
    titles = [
      "#{Faker::Company.name} announces new #{topic} breakthrough",
      "Is #{topic} overrated? My thoughts after 6 months",
      "The future of #{topic} looks incredible",
      "Why I switched from #{topics.sample} to #{topic}",
      "#{topic} news: Major update coming next month"
    ]
    content = Faker::Lorem.paragraph(sentence_count: 5) + "\n\n" + 
              "What are your thoughts on #{topic}? I've been following this space for a while and " +
              Faker::Lorem.paragraph(sentence_count: 3)
              
  when "gaming"
    titles = [
      "Just finished my #{topic} setup - here's what I learned",
      "#{topic} is getting out of hand",
      "Unpopular opinion: #{topic} was better 5 years ago",
      "My #{topic} collection is finally complete!",
      "Anyone else excited for the new #{topic} announcement?"
    ]
    content = "Been a gamer for #{rand(5..20)} years and " + Faker::Lorem.paragraph(sentence_count: 4) +
              "\n\nWhat's your experience with #{topic}?"
              
  when "music"
    # Fixed: Proper music-related content, NOT GPU prices!
    titles = [
      "Just discovered this amazing #{topic} artist",
      "#{topic} scene is really evolving",
      "Going to my first #{topic} concert next week!",
      "Started learning #{topic} - any tips?",
      "The state of #{topic} in #{Date.today.year}"
    ]
    content = "I've been into #{topic} for a while now and " + Faker::Lorem.paragraph(sentence_count: 4) +
              "\n\nAnyone else here into #{topic}? Share your favorite artists!"
              
  when "cooking"
    titles = [
      "Perfected my #{topic} technique!",
      "#{topic} disaster - learn from my mistakes",
      "Best #{topic} tips you've learned?",
      "My grandmother's #{topic} secret",
      "#{topic} on a budget - it's possible!"
    ]
    content = "Hey fellow cooks! " + Faker::Lorem.paragraph(sentence_count: 3) +
              "\n\nIngredients:\n- #{Faker::Food.ingredient}\n- #{Faker::Food.ingredient}\n- #{Faker::Food.ingredient}" +
              "\n\n" + Faker::Lorem.paragraph(sentence_count: 2)
              
  when "fitness"
    titles = [
      "#{topic} progress - 3 months in",
      "#{topic} myths that need to die",
      "Started #{topic} and I'm never going back",
      "#{topic} equipment recommendations?",
      "My #{topic} transformation journey"
    ]
    content = "Stats: #{rand(150..200)}lbs, #{rand(5..6)}'#{rand(4..11)}\", #{['M','F'].sample}\n\n" +
              Faker::Lorem.paragraph(sentence_count: 4) + "\n\nCurrent routine involves #{topic} " +
              "#{rand(3..6)} times per week."
              
  when "movies"
    titles = [
      "Just watched a #{topic} film - blown away",
      "#{topic} movies are underrated",
      "Ranking all #{topic} films from worst to best",
      "The problem with modern #{topic} movies",
      "Hidden gem: This #{topic} movie from #{rand(1990..2020)}"
    ]
    content = "No spoilers but " + Faker::Lorem.paragraph(sentence_count: 3) +
              "\n\nThe cinematography was #{['stunning', 'incredible', 'mediocre', 'disappointing'].sample} and " +
              Faker::Lorem.paragraph(sentence_count: 2) + "\n\nRating: #{rand(5..10)}/10"
              
  when "books"
    titles = [
      "Just finished reading about #{topic} - mind blown",
      "#{topic} book recommendations needed!",
      "Why #{topic} is my favorite genre",
      "#{topic} books that changed my perspective",
      "Reading challenge: One #{topic} book per month"
    ]
    content = "Currently reading: \"#{Faker::Book.title}\"\n\n" +
              Faker::Lorem.paragraph(sentence_count: 4) +
              "\n\nThe author's approach to #{topic} is really unique. " +
              "Would love to hear what others are reading!"
              
  when "science"
    titles = [
      "New #{topic} discovery changes everything",
      "ELI5: How does #{topic} actually work?",
      "#{topic} breakthrough at #{Faker::University.name}",
      "The #{topic} paradox nobody talks about",
      "#{topic} might not be what we thought"
    ]
    content = "Source: #{Faker::Internet.url}\n\n" +
              "Researchers have found that " + Faker::Lorem.paragraph(sentence_count: 4) +
              "\n\nThis could have major implications for #{topic}. " +
              Faker::Lorem.paragraph(sentence_count: 2)
              
  when "travel"
    titles = [
      "#{topic} in #{Faker::Address.country} - worth it?",
      "My #{topic} experience (with photos)",
      "#{topic} tips that saved my vacation",
      "Warning about #{topic} - please read",
      "Best #{topic} destinations for #{Date.today.year}"
    ]
    content = "Just got back from #{Faker::Address.country} and " +
              Faker::Lorem.paragraph(sentence_count: 3) +
              "\n\nBudget: $#{rand(500..5000)}\nDuration: #{rand(3..21)} days\n\n" +
              "The #{topic} aspect was definitely the highlight. " +
              Faker::Lorem.paragraph(sentence_count: 2)
              
  when "diy"
    titles = [
      "First #{topic} project - harder than expected",
      "#{topic} for beginners - where to start",
      "Spent $#{rand(50..500)} on #{topic} - here's the result",
      "#{topic} fail - what went wrong?",
      "My #{topic} workshop tour"
    ]
    content = "Tools needed:\n- #{Faker::Commerce.product_name}\n- #{Faker::Commerce.product_name}\n\n" +
              "Step 1: " + Faker::Lorem.sentence + "\nStep 2: " + Faker::Lorem.sentence +
              "\n\n" + Faker::Lorem.paragraph(sentence_count: 3) +
              "\n\nTotal time: #{rand(2..48)} hours"
  else
    titles = ["Interesting discussion about #{topic}"]
    content = Faker::Lorem.paragraph(sentence_count: 5)
  end
  
  { title: titles.sample, content: content }
end

# Create posts for each pond
ripples = []
ponds.each do |pond_data|
  pond = pond_data[:pond]
  topics = pond_data[:topics]
  
  # Each pond gets 5-15 posts
  rand(5..15).times do
    post_data = generate_post_content(pond.name, topics)
    ripple = Ripple.create!(
      title: post_data[:title],
      content: post_data[:content],
      user: pond.users.sample || users.sample,
      pond: pond,
      created_at: Faker::Time.between(from: 1.month.ago, to: Time.now),
      upvote_count: rand(0..100),
      downvote_count: rand(0..20),
      view_count: rand(10..1000)
    )
    ripples << ripple
    print "."
  end
end
puts " Created #{ripples.count} posts!"

puts "💬 Creating comments and replies..."

# Create comments on posts
comments = []
ripples.each do |ripple|
  # Each post gets 0-10 root comments
  rand(0..10).times do
    comment = Comment.create!(
      content: Faker::Lorem.paragraph(sentence_count: rand(1..4)),
      user: users.sample,
      ripple: ripple,
      created_at: Faker::Time.between(from: ripple.created_at, to: Time.now),
      upvote_count: rand(0..50),
      downvote_count: rand(0..10)
    )
    comments << comment
    
    # Some comments get replies (nested comments)
    if rand(1..100) > 50
      rand(1..3).times do
        reply = Comment.create!(
          content: Faker::Lorem.paragraph(sentence_count: rand(1..3)),
          user: users.sample,
          ripple: ripple,
          parent: comment,
          created_at: Faker::Time.between(from: comment.created_at, to: Time.now),
          upvote_count: rand(0..20),
          downvote_count: rand(0..5)
        )
        
        # Some replies get replies (deeper nesting)
        if rand(1..100) > 70
          Comment.create!(
            content: Faker::Lorem.sentence(word_count: rand(5..20)),
            user: users.sample,
            ripple: ripple,
            parent: reply,
            created_at: Faker::Time.between(from: reply.created_at, to: Time.now),
            upvote_count: rand(0..10),
            downvote_count: rand(0..2)
          )
        end
      end
    end
  end
  print "."
end
puts " Created #{Comment.count} comments!"

puts "👍 Creating votes..."

# Users vote on posts
users.each do |user|
  # Each user votes on 10-30 random posts
  ripples.sample(rand(10..30)).each do |ripple|
    Vote.find_or_create_by(
      user: user,
      voteable: ripple
    ) do |vote|
      vote.vote_type = rand(1..100) > 20 ? 1 : -1  # 80% upvotes, 20% downvotes
    end
  end
  print "."
end

# Users vote on comments
users.each do |user|
  # Each user votes on 5-20 random comments
  Comment.all.sample(rand(5..20)).each do |comment|
    Vote.find_or_create_by(
      user: user,
      voteable: comment
    ) do |vote|
      vote.vote_type = rand(1..100) > 15 ? 1 : -1  # 85% upvotes, 15% downvotes
    end
  end
  print "."
end
puts " Created #{Vote.count} votes!"

puts "👁️ Creating views..."

# Simulate post views
ripples.each do |ripple|
  # Random users view each post
  users.sample(rand(1..20)).each do |user|
    View.create!(
      user: user,
      ripple: ripple,
      created_at: Faker::Time.between(from: ripple.created_at, to: Time.now)
    )
  end
  print "."
end
puts " Created #{View.count} views!"

puts "🚨 Creating reports..."

# Create some reports for moderation testing
report_reasons = Report::REASONS.keys.map(&:to_s)

# Report some posts
ripples.sample(5).each do |ripple|
  reporter = users.sample
  Report.create!(
    reporter: reporter,
    reported: ripple,
    reason: report_reasons.sample,
    details: Faker::Lorem.paragraph(sentence_count: 2),
    status: ['pending', 'pending', 'resolved', 'dismissed'].sample,
    created_at: Faker::Time.between(from: 1.week.ago, to: Time.now)
  )
  print "."
end

# Report some comments
Comment.all.sample(5).each do |comment|
  reporter = users.sample
  Report.create!(
    reporter: reporter,
    reported: comment,
    reason: report_reasons.sample,
    details: Faker::Lorem.paragraph(sentence_count: 2),
    status: ['pending', 'pending', 'resolved', 'dismissed'].sample,
    created_at: Faker::Time.between(from: 1.week.ago, to: Time.now)
  )
  print "."
end
puts " Created #{Report.count} reports!"

puts "🔔 Creating notifications..."

# Create some notifications for users
users.sample(10).each do |user|
  # Post deleted notification
  if rand(1..100) > 70
    Notification.create!(
      user: user,
      title: "Your post was removed",
      message: "Your post was removed by an administrator for the following reason: Violation of community guidelines",
      notification_type: "post_deleted",
      read: [true, false].sample,
      created_at: Faker::Time.between(from: 1.week.ago, to: Time.now)
    )
  end
  
  # Report resolved notification
  if rand(1..100) > 60
    Notification.create!(
      user: user,
      title: "Your report has been resolved",
      message: "Thank you for helping keep our community safe. The reported content has been removed.",
      notification_type: "report_resolved",
      read: [true, false].sample,
      created_at: Faker::Time.between(from: 1.week.ago, to: Time.now)
    )
  end
  print "."
end
puts " Created #{Notification.count} notifications!"

puts "\n✅ Seeding complete!"
puts "========================"
puts "Created:"
puts "  • #{User.count} users (1 admin: username 'admin', password 'password123')"
puts "  • #{Pond.count} ponds"
puts "  • #{Ripple.count} posts"
puts "  • #{Comment.count} comments"
puts "  • #{Vote.count} votes"
puts "  • #{View.count} views"
puts "  • #{Report.count} reports"
puts "  • #{Notification.count} notifications"
puts "========================"
puts "You can now log in with:"
puts "  Username: admin"
puts "  Email: admin@ribbit.com"
puts "  Password: password123"
puts "Or any user email with password: password123"