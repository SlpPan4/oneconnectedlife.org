puts "Seeding Fernando Flores (bot)..."
User.find_or_create_by!(email_address: "fernando@promisetracker.bot") do |u|
  u.name = "Fernando Flores"
  u.password = SecureRandom.hex(32)
  u.bot = true
  u.admin = true
  u.onboarding_completed = true
end

puts "Seeding training lessons..."
TrainingLesson.find_or_create_by!(slug: "what-is-a-promise") do |l|
  l.title = "What Is a Promise?"
  l.position = 1
  l.free = true
  l.published = true
  l.body = <<~HTML
    <p>Most people think of a promise as a personal intention — something you plan to do. But a promise is actually a <strong>commitment between two people</strong>.</p>

    <p>When you make a promise, you're not just setting a goal for yourself. You're creating an agreement with someone who is now counting on you. That's what makes it different from a wish, a plan, or a maybe.</p>

    <h2>The Anatomy of a Promise</h2>

    <p>A well-formed promise has four parts:</p>

    <ul>
      <li><strong>A performer</strong> — the person who commits to act</li>
      <li><strong>A customer</strong> — the person who accepts and will assess the outcome</li>
      <li><strong>Conditions of satisfaction</strong> — what "done" looks like, agreed by both sides</li>
      <li><strong>A deadline</strong> — when it will be done by</li>
    </ul>

    <p>Without any of these, you don't have a promise — you have a vague intention.</p>

    <h2>Why This Matters</h2>

    <p>Tolstoy wrote: <em>"A man is like a fraction whose numerator is what he is, and whose denominator is what he thinks of himself. The larger the denominator, the smaller the fraction."</em></p>

    <p>We tend to overestimate how reliable we are. The gap between how we see ourselves and how others experience us is where integrity lives — or dies. Formal promises close that gap by making commitments visible and measurable.</p>
  HTML
end

TrainingLesson.find_or_create_by!(slug: "possibilities-vs-commitments") do |l|
  l.title = "Possibilities vs. Commitments"
  l.position = 2
  l.free = true
  l.published = true
  l.body = <<~HTML
    <p>Your head is full of things you'd like to do. Exercise more. Learn a language. Call your parents. These are <strong>possibilities</strong> — and there's nothing wrong with them.</p>

    <p>But a possibility is not a commitment. The moment you say "I will do X for you by Friday," something changes. You've moved from the realm of private intention into a shared agreement.</p>

    <h2>The Shift</h2>

    <p>Possibilities float. Commitments land. The difference is:</p>

    <ul>
      <li>A possibility lives in your head. A commitment lives between two people.</li>
      <li>A possibility can quietly fade. A commitment, if broken, has consequences someone else feels.</li>
      <li>A possibility has no deadline. A commitment does.</li>
    </ul>

    <p>This app isn't for your maybes. It's for the things you mean.</p>

    <h2>When to Commit</h2>

    <p>Not everything should be a promise. Use promises for things where:</p>

    <ul>
      <li>Someone else is counting on the outcome</li>
      <li>You want honest feedback on your follow-through</li>
      <li>You're ready to be measured — not just motivated</li>
    </ul>
  HTML
end

TrainingLesson.find_or_create_by!(slug: "the-lifecycle") do |l|
  l.title = "The Promise Lifecycle"
  l.position = 3
  l.free = false
  l.published = true
  l.body = <<~HTML
    <p>Every promise moves through a lifecycle — from offer to resolution.</p>

    <h2>The Stages</h2>

    <ol>
      <li><strong>Offer</strong> — You propose a promise with clear terms</li>
      <li><strong>Acceptance</strong> — The customer agrees (or declines, or negotiates)</li>
      <li><strong>Active</strong> — The clock is ticking</li>
      <li><strong>Resolution</strong> — Fulfilled, renegotiated, or lapsed</li>
      <li><strong>Assessment</strong> — The customer says whether they're satisfied</li>
    </ol>

    <p>Understanding this lifecycle is the foundation for managing your commitments with integrity.</p>
  HTML
end

puts "Seeding challenges..."
Challenge.find_or_create_by!(verification_key: "fifteen_in_seven") do |c|
  c.name = "The 15-Day Sprint"
  c.description = "Make 15 promises in 7 days and keep at least 13. Can you do it?"
  c.target_count = 15
  c.success_threshold = 13
  c.duration_days = 7
  c.reward_text = "You kept your word 13 times in a week. Most people never make a single formal promise. You made 15. That's not a streak — that's a practice."
  c.available = true
end

Challenge.find_or_create_by!(verification_key: "first_customer") do |c|
  c.name = "Find Your First Customer"
  c.description = "Invite a friend to be your accountability partner. When they sign up and accept a promise, you both win."
  c.target_count = 1
  c.success_threshold = 1
  c.duration_days = 10
  c.reward_text = "You found someone willing to hold you accountable. That takes courage — from both of you."
  c.available = true
end

puts "Seeding dev/staging users..." unless Rails.env.production?
unless Rails.env.production?
  User.find_or_create_by!(email_address: "admin@promisetracker.dev") do |u|
    u.name = "Joe Admin"
    u.password = "password123"
    u.admin = true
    u.onboarding_completed = true
    u.timezone = "Europe/Amsterdam"
  end

  mihai = User.find_or_create_by!(email_address: "mihai.banulescu@gmail.com") do |u|
    u.name = "Mihai Banulescu"
    u.password = "password123"
    u.admin = true
    u.onboarding_completed = true
    u.timezone = "Europe/Amsterdam"
  end

  # Enable all available modules for Mihai
  ModuleDefinition.keys.each do |key|
    next unless ModuleDefinition.find(key).available?
    mihai.module_registrations.find_or_create_by!(module_key: key.to_s) do |r|
      r.status = "active"
      r.enabled_at = Time.current
    end
  end

end

puts "Seeding verbs..."
verbs = {
  "Programming" => %w[Debugging Refactoring Planning Testing Reviewing Deploying],
  "Writing" => %w[Drafting Editing Research Outlining],
  "Organizing" => [ "Inboxes", "Filing", "Tidying", "Planning" ],
  "Communication" => %w[Email Calls Meetings Messaging],
  "Learning" => %w[Reading Courses Practice Notes],
  "Design" => %w[Wireframing Prototyping Sketching],
  "Admin" => %w[Invoicing Scheduling Bookkeeping],
  "Coaching" => %w[Preparing Delivering Reviewing],
  "Creating" => %w[Recording Filming Editing Composing],
  "Exercise" => %w[Running Yoga Weights Walking Dancing],
  "Self-care" => %w[Meditating Journaling Resting Cooking],
  "Building" => %w[Assembling Repairing Crafting]
}

# Verb uniqueness is scoped on (name, parent_id) only — not user_id — so
# match find_or_create_by to that scope, then ensure user_id is nil for system verbs.
def upsert_system_verb!(name:, parent: nil)
  verb = Verb.find_or_create_by!(name: name, parent: parent)
  verb.update!(user: nil) if verb.user_id.present?
  verb
end

verbs.each do |parent_name, children|
  parent = upsert_system_verb!(name: parent_name)
  children.each do |child_name|
    upsert_system_verb!(name: child_name, parent: parent)
  end
end

# Top-level verbs (no children)
%w[Presenting Facilitating Networking Shopping Exploring Brainstorming Analyzing Strategizing Negotiating Volunteering].each do |name|
  upsert_system_verb!(name: name)
end

puts "Seeding T-Group event..."
t_group_event = Event.find_or_create_by!(title: "T-Group", event_type: "recurring") do |e|
  e.description = "A weekly practice of presence in a group setting."
  e.location = "Zoom"
  e.status = "published"
  e.module_key = "connection_games"
  e.timezone = "Europe/Amsterdam"
end

# Generate EventSessions for the next 8 Wednesdays at 17:00 CET
require "active_support/core_ext/date"
next_wednesday = Date.current
next_wednesday += 1 until next_wednesday.wednesday?
8.times do |i|
  session_date = next_wednesday + (i * 7).days
  starts_at = session_date.in_time_zone("Europe/Amsterdam").change(hour: 17, min: 0)
  ends_at = starts_at + 90.minutes
  EventSession.find_or_create_by!(event: t_group_event, starts_at: starts_at) do |s|
    s.ends_at = ends_at
    s.status = "scheduled"
  end
end

puts "Seeding poems..."
load Rails.root.join("db/seeds/poems.rb")

puts "Seeding module settings..."
ModuleDefinition.keys.each do |key|
  defaults = ModuleDefinition::DEFINITIONS[key]
  visibility = %i[promise_tracker action_game connection_games education authentic_poetry].include?(key) ? "public" : "hidden"
  ModuleSetting.find_or_create_by!(module_key: key.to_s) do |s|
    s.visibility = visibility
    s.access_type = defaults[:access_type]&.to_s
  end
end

unless Rails.env.production?
  puts "Seeding sample video and participants..."

  participant = Participant.find_or_create_by!(name: "Mihai Banulescu")
  guest = Participant.find_or_create_by!(name: "Test Participant")

  video = Video.find_or_create_by!(youtube_id: "dQw4w9WgXcQ") do |v|
    v.title = "Sample CG Session — Seed Data"
    v.description = "A sample video for testing the video pipeline and display."
    v.status = "published"
    v.recorded_on = Date.current
    v.tldr = "A sample Connection Games session used for staging/development testing."
    v.summary = "This is a seeded video record for testing. It uses a well-known YouTube ID so the embed works."
    v.chapters = "0:00 Intro\n0:30 Noticing Game\n1:00 Wrap-up"
    v.transcript = "[0:00] Hello everyone, welcome to this test session.\n[0:15] Let's start with the Noticing Game.\n[0:30] I notice I'm feeling calm right now."
  end

  VideoParticipant.find_or_create_by!(video: video, participant: participant) do |vp|
    vp.role = "host"
  end
  VideoParticipant.find_or_create_by!(video: video, participant: guest) do |vp|
    vp.role = "participant"
  end
  VideoModule.find_or_create_by!(video: video, module_key: "connection_games")
end

require_relative "seeds/missing_manual_questions"

puts "Done!"
