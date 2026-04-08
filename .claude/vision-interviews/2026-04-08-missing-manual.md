# Vision Interview: The Missing Manual module

**Date:** 2026-04-08
**Participants:** Mihai Banulescu + Claude
**Topic:** The Missing Manual — a not-yet-implemented OCL module
**Source materials:** PhD-advisor original (friend's), Mihai's dating-context adaptation, Mihai's general spreadsheet

---

## Frame

The Missing Manual is a not-yet-implemented OCL module where users author a structured self-disclosure document — categorized questions with answers and an importance rating — that they share with people entering an important relationship with them (academic advisor/student, dating, work, friendship). Format: **Category → Question → Answer → Importance**, possibly with context-specific question sets.

---

## Q&A

**Q1 — When you imagine someone *using* their Missing Manual in real life, what's the moment that matters most: filling out, sharing, or referring back?**

> Sharing it is the most important, but definitely requires the also-important articulation. Referring back to it is interesting — there's another module in mind about repair (The Yes Dear process) which leads from implicit unconscious expectations to explicit conscious **agreements**, but only after emotional upset lets us know a boundary was crossed. The Missing Manual (aka frontloading questions) can also lead to agreements — which we should capture, and make room for, on our site.

**Insight noted:** Both Missing Manual (proactive) and Yes Dear (reactive) converge on the same artifact: explicit **agreements** between two people. This is a cross-module primitive.

**Q2 — Is a person's Missing Manual one document shared with many, a different document per relationship/context, or a shared two-column artifact between two specific people?**

> Start with one document (a summary of questions and answers/preferences). Some questions are only appropriate in certain contexts — e.g., "do you want children" is critical for dating but inappropriate for work or mentor/teacher. Each Q&A entry should have checkboxes for context: dating, work, mentor/teacher, plus deep non-romantic friendship.

**Q3 — How does sharing actually happen? Link, OCL invitation, PDF, or hybrid? Does the recipient need to be on OCL?**

> Surprisingly like (c) PDF — but PDFs go stale. So more like (b) OCL-based — give people access to it. Those who care less about privacy (like me) might choose to make this public and put it on their public profile.

**Q4 — Where do questions come from: curated catalog, free-form, or both? And keep importance rating?**

> Capture all the questions from the sheets (and think of new ones too) for now. Users should be able to pick and choose which they answer. Use a seeds file. Free-form sounds scary, but there's wisdom in user-generated questions — give them a chance to create them, though new questions require post-facto admin/steward confirmation. Approved questions become available to the community. Importance to someone is almost as important as their answer. Use the **Hell Yes Scale**.

**Hell Yes Scale (canonical):**
- Hell Yes (sometimes Fuck Yes)
- Excited Yes
- Clear Yes
- Sure
- Maybe
- No

This scale should be a shared OCL primitive — usable beyond the Missing Manual module.

**Q5 — How does someone get started? Guided onboarding, browse-and-answer, daily trickle, or share-triggered?**

> (c) trickle — but not one question at a time. Give them a page with 1–3 questions at a time (maybe just 1 is preferable).

**Q6 — Anti-requirements: what should the Missing Manual explicitly NOT be?**

> - "What's your MBTI" or Enneagram could TOTALLY fit as one part of this — they're valid answers to questions.
> - It kind of IS about compatibility, but the goal is to anticipate and soften future conflict (not avoid people altogether).
> - Semi-private covers it. There's a part of this (communication preferences) that should DEFINITELY be public — "Can I call you without texting? WhatsApp or Signal?"
> - Definitely not a journal.
> - Definitely not therapy — but one of the questions is "How do I know you're not okay?"
> - Yes, strictly personal — OCL never aggregates or analyzes.

---

## Vision Statement (confirmed)

> **The Missing Manual** is an OCL module where users author a personal self-disclosure document — a curated set of questions ("How do you give feedback?", "What's your processing time?", "How will I know you're not okay?") with their own answers and an importance rating on the Hell Yes Scale — and share it with people entering important relationships with them.
>
> Its purpose is to make **implicit expectations explicit before they become friction**, complementing the future *Yes Dear* repair module (which makes them explicit *after* an upset). Both feed into shared **agreements** between two people.
>
> Each entry is **context-tagged** (work, mentor/teacher, dating, deep friendship) and has **its own privacy level** (some on the public profile, most shared per-relationship via OCL). Users start from a **seeded catalog**, can suggest **new questions** (admin-approved into the shared catalog), and fill it out via a **trickle of one (or up to three) questions per page**.
>
> **Importance** uses the **Hell Yes Scale** (Hell Yes / Excited Yes / Clear Yes / Sure / Maybe / No) — a primitive that lives as a shared concept across OCL.
>
> **Tone is playful, warm, generous — never clinical.** A friend who wrote one for her lover/boss called hers "The care and feeding of [Name]" — that phrase captures the spirit. Possible subtitle: *"The Missing Manual — the care and feeding of you."*
>
> It is **not** a personality test result, **not** a journal, **not** therapy, and OCL **never aggregates or analyzes** the answers. (MBTI/Enneagram *can* be answers to questions, but they're just answers — not inferences the system makes.)

---

## Must-haves (v1)

1. `MissingManualQuestion` model — seeded catalog from the three sheets + Claude additions (`category`, `text`, `position`, `approved` boolean for moderation).
2. `MissingManualEntry` model — user's answer (`user`, `question`, `answer` text, `importance` enum on Hell Yes Scale, `contexts` array, `privacy` enum).
3. **Hell Yes Scale** as a shared primitive (Ruby module + db enum) — usable beyond this module.
4. Context tagging per entry — checkboxes for `work`, `mentor_teacher`, `dating`, `deep_friendship`.
5. Per-entry privacy — `private` / `shared` / `public`.
6. Trickle fill-out flow — one (or up to 3) questions per page, "next" button, can skip, can come back.
7. The Manual page — read view of the user's own manual, organized by category, showing answer + importance + tags + privacy badge.
8. Sharing flow — pick a person (OCL user) + a context, grant them access. They see only entries tagged for that context with privacy `shared` or `public`.
9. Public profile integration — entries with privacy `public` show on `/who-is/:handle`.
10. Custom question proposal — user adds their own question; goes to admin moderation queue; once approved, joins the shared catalog for everyone.
11. Playful copy throughout — "The care and feeding of [Name]" as the document title, warm tone in prompts.

## Nice-to-haves

1. Completion / progress indicator — "you've answered 12 / 87 questions" without survey-feel.
2. Suggested questions for context — "Sharing for dating? You haven't answered these 5 yet."
3. Linking entries to **agreements** — once Yes Dear exists, an answered entry can graduate into a mutual agreement.
4. Change history / versioning — "she updated her communication preferences last month."
5. Inviting non-OCL recipients — magic link signup just to read someone's manual.
6. Read receipts — "[name] read your manual on April 5."
7. Per-context privacy override — "this answer is private *except* in my dating context."
8. Onboarding tour — guided first-time experience walking through 5 starter questions.

## Anti-requirements

1. No personality test inference — MBTI/Enneagram can be *answers*, not platform-inferred labels.
2. No compatibility scores between users.
3. No journaling / no time-stream of entries — it's a stable doc, not a feed.
4. No therapy prompts.
5. No platform aggregation / analytics — OCL never reads, summarizes, or aggregates user answers across users.
6. No public-by-default — privacy default is `private`. Public is opt-in per entry.
7. No PDF as primary delivery.
8. No personality categories OCL invents — categories come from the seeded question set, evolved by community.

---

## Resulting GitHub issue
bluemihai/oneconnectedlife.org#171
