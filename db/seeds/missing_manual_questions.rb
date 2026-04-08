# Seeds for the Missing Manual question catalog.
#
# Drawn from three source sheets:
#   - The PhD-advisor original (a friend's user manual to her PhD advisor)
#   - Mihai's dating-context adaptation
#   - Mihai's general spreadsheet
#
# Each question has a thoughtful default importance on the Hell Yes Scale
# and a default context list (empty = relevant in all contexts).
#
# Idempotent: re-running seeds won't dupe (find_or_create_by on text).

puts "Seeding Missing Manual questions..."

ALL = [:work, :mentor_teacher, :dating, :deep_friendship].freeze

QUESTIONS = [
  # ─── Communication ─────────────────────────────────────────────────────
  { cat: "Communication", text: "What's the best way to reach me?",                                    imp: "hell_yes",    ctx: [] },
  { cat: "Communication", text: "Can you call me without texting first, or do I prefer warning?",     imp: "excited_yes", ctx: [] },
  { cat: "Communication", text: "WhatsApp, Signal, SMS, email — which channel for which kind of thing?", imp: "excited_yes", ctx: [] },
  { cat: "Communication", text: "What's my realistic response time?",                                  imp: "clear_yes",   ctx: [] },
  { cat: "Communication", text: "Do I prefer voice notes or typed messages?",                          imp: "sure",        ctx: [] },
  { cat: "Communication", text: "How much processing time do I need before I can respond to something hard?", imp: "hell_yes", ctx: [] },
  { cat: "Communication", text: "Do I do better with direct feedback or gentle framing?",              imp: "excited_yes", ctx: [] },
  { cat: "Communication", text: "What helps me actually hear something difficult?",                    imp: "hell_yes",    ctx: [] },
  { cat: "Communication", text: "How do I prefer to give feedback?",                                   imp: "clear_yes",   ctx: [] },
  { cat: "Communication", text: "What conversational habits of others land badly for me?",             imp: "clear_yes",   ctx: [] },

  # ─── Conflict & Repair ─────────────────────────────────────────────────
  { cat: "Conflict & Repair", text: "What does it look like when I'm shutting down?",                 imp: "hell_yes",    ctx: [] },
  { cat: "Conflict & Repair", text: "What do I need when I've been triggered?",                        imp: "hell_yes",    ctx: [] },
  { cat: "Conflict & Repair", text: "How long do I usually need before I can come back to a hard conversation?", imp: "excited_yes", ctx: [] },
  { cat: "Conflict & Repair", text: "What's a good repair gesture from someone I'm upset with?",       imp: "excited_yes", ctx: [] },
  { cat: "Conflict & Repair", text: "What lands as an apology for me, and what doesn't?",              imp: "excited_yes", ctx: [] },
  { cat: "Conflict & Repair", text: "When I'm in a fight-or-flight state, what helps me regulate?",   imp: "hell_yes",    ctx: [] },
  { cat: "Conflict & Repair", text: "Are there things you should avoid saying in the heat of a moment?", imp: "clear_yes", ctx: [] },

  # ─── Care & Wellbeing ──────────────────────────────────────────────────
  { cat: "Care & Wellbeing", text: "How will you know I'm not okay?",                                 imp: "hell_yes",    ctx: [] },
  { cat: "Care & Wellbeing", text: "What helps me decompress at the end of a hard day?",              imp: "excited_yes", ctx: [] },
  { cat: "Care & Wellbeing", text: "What do I need when I'm sick?",                                    imp: "clear_yes",   ctx: [] },
  { cat: "Care & Wellbeing", text: "What kind of support actually helps me — vs. what people usually offer?", imp: "hell_yes", ctx: [] },
  { cat: "Care & Wellbeing", text: "Do I want to be cheered up, or witnessed?",                        imp: "excited_yes", ctx: [] },
  { cat: "Care & Wellbeing", text: "What are my non-negotiables for taking care of myself?",          imp: "clear_yes",   ctx: [] },
  { cat: "Care & Wellbeing", text: "Are there foods, environments, or sensory things I really can't handle?", imp: "clear_yes", ctx: [] },
  { cat: "Care & Wellbeing", text: "What's my relationship with sleep?",                               imp: "sure",        ctx: [] },

  # ─── Work & Collaboration ──────────────────────────────────────────────
  { cat: "Work & Collaboration", text: "When am I at my best during the day?",                        imp: "excited_yes", ctx: [:work, :mentor_teacher] },
  { cat: "Work & Collaboration", text: "How much deep, uninterrupted time do I need to do good work?", imp: "hell_yes",   ctx: [:work, :mentor_teacher] },
  { cat: "Work & Collaboration", text: "How do I feel about meetings — and what makes one worth my time?", imp: "clear_yes", ctx: [:work, :mentor_teacher] },
  { cat: "Work & Collaboration", text: "What kind of feedback at work helps me grow, vs. shuts me down?", imp: "excited_yes", ctx: [:work, :mentor_teacher] },
  { cat: "Work & Collaboration", text: "Do I prefer working solo, in pairs, or in groups?",            imp: "clear_yes",   ctx: [:work, :mentor_teacher] },
  { cat: "Work & Collaboration", text: "How do I handle deadlines and pressure?",                      imp: "clear_yes",   ctx: [:work, :mentor_teacher] },
  { cat: "Work & Collaboration", text: "What kinds of tasks drain me, and what kinds energize me?",   imp: "excited_yes", ctx: [:work, :mentor_teacher] },

  # ─── Closeness & Intimacy ──────────────────────────────────────────────
  { cat: "Closeness & Intimacy", text: "Do I want children?",                                          imp: "hell_yes",    ctx: [:dating] },
  { cat: "Closeness & Intimacy", text: "What's my orientation around monogamy / non-monogamy?",       imp: "hell_yes",    ctx: [:dating] },
  { cat: "Closeness & Intimacy", text: "What are my love languages — both giving and receiving?",    imp: "excited_yes", ctx: [:dating, :deep_friendship] },
  { cat: "Closeness & Intimacy", text: "How much alone time do I need to stay sane?",                  imp: "excited_yes", ctx: [:dating, :deep_friendship] },
  { cat: "Closeness & Intimacy", text: "What does intimacy mean to me, beyond the physical?",         imp: "excited_yes", ctx: [:dating] },
  { cat: "Closeness & Intimacy", text: "What are my deal-breakers in a close relationship?",          imp: "hell_yes",    ctx: [:dating, :deep_friendship] },
  { cat: "Closeness & Intimacy", text: "How do I want to be loved on a hard day?",                     imp: "excited_yes", ctx: [:dating, :deep_friendship] },

  # ─── Values & Identity ─────────────────────────────────────────────────
  { cat: "Values & Identity", text: "What are the values I actually live by (not just admire)?",     imp: "clear_yes",   ctx: [] },
  { cat: "Values & Identity", text: "What's my relationship with spirituality or the sacred?",        imp: "sure",        ctx: [] },
  { cat: "Values & Identity", text: "Where do I sit politically, and how much does it matter to me in close relationships?", imp: "sure", ctx: [:dating, :deep_friendship] },
  { cat: "Values & Identity", text: "MBTI / Enneagram / Big Five — anything that helps you understand me?", imp: "maybe", ctx: [] },
  { cat: "Values & Identity", text: "What's a story from my past that explains a lot about me?",     imp: "clear_yes",   ctx: [] },
  { cat: "Values & Identity", text: "What do I most want to be known for?",                            imp: "clear_yes",   ctx: [] },
  { cat: "Values & Identity", text: "What's something people often misunderstand about me?",          imp: "excited_yes", ctx: [] }
].freeze

QUESTIONS.each_with_index do |q, idx|
  position_in_category = QUESTIONS[0..idx].count { |x| x[:cat] == q[:cat] }
  MissingManualQuestion.find_or_create_by!(text: q[:text]) do |record|
    record.category           = q[:cat]
    record.position           = position_in_category
    record.default_importance = q[:imp]
    record.default_contexts   = q[:ctx].map(&:to_s)
    record.visibility         = :seeded
  end
end

puts "  Missing Manual: #{MissingManualQuestion.count} questions seeded"
