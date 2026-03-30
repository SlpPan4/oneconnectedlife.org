# Connection Games catalog
# Sources: Coda "Connection Games Manual" doc + intro workshop PDF (Apr 2026) + cgroup seeds
#
# To re-import richer data from Coda (rules, descriptions, stewards):
#   rails coda:import_connection_games

GAMES = [
  # ── Foundational ──────────────────────────────────────────────────
  {
    name: "T-Group", position: 1,
    connection_level: "group", intensity: "medium", domain: "transpersonal",
    complexity: "complex", importance: "foundational",
    haiku: "Practicing presence\nNow, over past and future\nFeelings, over thoughts",
    aliases: "Slow Tea"
  },
  {
    name: "Birthday Circles", position: 2,
    connection_level: "other", intensity: "mild", domain: "interpersonal",
    complexity: "very_complex", importance: "foundational",
    haiku: "Authentically and\nProfoundly being with what\nArises and is",
    aliases: "Wedding Circles, Circling"
  },

  # ── Core ──────────────────────────────────────────────────────────
  {
    name: "IPRs", position: 3,
    connection_level: "other", intensity: "medium", domain: "interpersonal",
    complexity: "medium", importance: "core",
    aliases: "InterPersonal Reveals"
  },
  {
    name: "Council", position: 4,
    connection_level: "source", intensity: "mild", domain: "transpersonal",
    complexity: "medium", importance: "core",
    haiku: "Authentically and\nProfoundly being with what\nArises and is",
    aliases: "Talking Stick Meditation"
  },
  {
    name: "After Care Circle (ACC)", position: 5,
    connection_level: "group", intensity: "medium", domain: "interpersonal",
    complexity: "complex", importance: "core",
    aliases: "ACC, After Care Circles"
  },
  {
    name: "Dating Game", position: 6,
    connection_level: "other", intensity: "hot", domain: "personal",
    complexity: "medium", importance: "core",
    aliases: "The Dating Game"
  },
  {
    name: "Dark Reflections", position: 7,
    connection_level: "other", intensity: "hot", domain: "interpersonal",
    complexity: "complex", importance: "core",
    aliases: "Withholds Game"
  },
  {
    name: "Circle of Chiefs", position: 8,
    connection_level: "group", intensity: "medium", domain: "interpersonal",
    complexity: "medium", importance: "core"
  },

  # ── Important ─────────────────────────────────────────────────────
  {
    name: "Alive Authentic Appreciations (AAA)", position: 9,
    connection_level: "other", intensity: "mild", domain: "personal",
    complexity: "simple", importance: "important",
    aliases: "AAAs, My Friend Jesse"
  },
  {
    name: "Wild Card", position: 10,
    connection_level: "group", intensity: "hot", domain: "interpersonal",
    complexity: "complex", importance: "important", wild_card: true,
    haiku: "Random secret game\nRevealed to those edgy souls\nWho choose it blindly"
  },
  {
    name: "Butterfly-on-the-Wall", position: 11,
    connection_level: "group", intensity: "mild", domain: "interpersonal",
    complexity: "simple", importance: "important"
  },
  {
    name: "Heartfelt Questions", position: 12,
    connection_level: "source", intensity: "mild", domain: "personal",
    complexity: "simple", importance: "important"
  },

  # ── Good ──────────────────────────────────────────────────────────
  {
    name: "Business But", position: 13,
    connection_level: "self", intensity: "hot", domain: "personal",
    complexity: "simple", importance: "good",
    aliases: "Hot Plate"
  },
  {
    name: "JPC", position: 14,
    connection_level: "source", intensity: "mild", domain: "personal",
    complexity: "medium", importance: "good",
    aliases: "Juicy Philosophical Conversation"
  },
  {
    name: "FeedForward", position: 15,
    connection_level: "self", intensity: "mild", domain: "personal",
    complexity: "simple", importance: "good",
    aliases: "Advice Game"
  },
  {
    name: "Deep SmallTalk", position: 16,
    connection_level: "self", intensity: "mild", domain: "personal",
    complexity: "simple", importance: "good"
  },
  {
    name: "Cross-Shares", position: 17,
    connection_level: "world", intensity: "mild", domain: "interpersonal",
    complexity: "simple", importance: "good",
    aliases: "Weave the Quilt"
  },
  {
    name: "NVC", position: 18,
    connection_level: "other", intensity: "medium", domain: "personal",
    complexity: "medium", importance: "good",
    aliases: "Nonviolent Communication"
  },
  {
    name: "Noticing Game", position: 19,
    connection_level: "group", intensity: "medium", domain: "interpersonal",
    complexity: "simple", importance: "good"
  },
  {
    name: "Organic Circle", position: 20,
    connection_level: "group", intensity: "medium", domain: "interpersonal",
    complexity: "complex", importance: "good"
  },
  {
    name: "Ground of Health", position: 21,
    connection_level: "self", intensity: "mild", domain: "personal",
    complexity: "simple", importance: "good"
  },
  {
    name: "I Want Game", position: 22,
    connection_level: "self", intensity: "spicy", domain: "personal",
    complexity: "simple", importance: "good"
  },

  # ── Optional ──────────────────────────────────────────────────────
  {
    name: "I Love Game", position: 23,
    connection_level: "self", intensity: "mild", domain: "personal",
    complexity: "simple", importance: "optional",
    aliases: "The I Love Game, Creative Intros"
  },
  {
    name: "Yes/No Game", position: 24,
    connection_level: "group", intensity: "hot", domain: "interpersonal",
    complexity: "medium", importance: "optional",
    aliases: "The Yes/No Game, Edges and Boundaries"
  },
  {
    name: "Physical Play", position: 25,
    connection_level: "group", intensity: "medium", domain: "interpersonal",
    complexity: "medium", importance: "optional",
    aliases: "Somatic Truth Meditation"
  },
  {
    name: "Poof!", position: 26,
    connection_level: "group", intensity: "mild", domain: "interpersonal",
    complexity: "simple", importance: "optional"
  },
  {
    name: "Fly-on-the-Wall", position: 27,
    connection_level: "group", intensity: "hot", domain: "interpersonal",
    complexity: "simple", importance: "optional"
  }
].freeze

GAMES.each do |attrs|
  game = ConnectionGame.find_or_initialize_by(name: attrs[:name])
  game.assign_attributes(attrs)
  game.save!
end

puts "Seeded #{ConnectionGame.count} connection games."
