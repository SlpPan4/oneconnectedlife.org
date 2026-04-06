# One Connected Life — Product Requirements Document

**Version:** 0.1 (Draft)
**Author:** Mihai Banulescu
**Date:** 2026-03-27

---

## 1. Vision

One Connected Life (OCL) is a nonprofit foundation dedicated to bringing more alignment to the world. The philosophy: "how you do one thing is how you do everything."

OCL is a single platform that housves multiple interconnected projects — each one a different lens on living with integrity, connection, and intentionality. Users sign up once, discover projects that resonate with them, and gradually unlock more of the platform.

## 2. Business Context

- **Solo founder/developer** with ~3 hours/day available
- **Connection Games** is the established brand (10 years, paying training clients, revenue-generating)
- Berlin and Amsterdam weekend workshops planned for **May 2026**
- Revenue model: subscriptions, one-time purchases (video courses), donations. Per-project and bundled pricing.
- Multiple vanity domains (connectiongames.net, formalpromises.org, etc.) all serving one app

## 3. Priorities

### MUST HAVE

**Connection Games** (connectiongames.net) — ACTIVE, REVENUE
In-person and Zoom experiences combining relational practices. A "game night" format where players choose from a menu of activities — Circling, T-Group, Blues Dancing, peer support — each described with a haiku. Games have rounds, groups, locations, hosts/cohosts, RSVPs, and attendance tracking. Wild cards add spontaneity.
- Core domain: Games → Rounds → Groups → Participations; Activities, Containers, Locations, RSVPs, Menu Items, Offerings, Videos
- Status: Two codebases — `cgroup` (Rails 5, ERD + assets) and `connectiongames.org` (current site). Needs consolidation.

**CoBALT** (Community Building And Leadership Training) — ACTIVE
Facilitator training program, broader than CG — community building and leadership. The feeder into both CG facilitation and the Coaching Collective.

**OCL Coaching Collective** — ACTIVE
Values-aligned coaching collective. Pipeline: CG participant → coaching client → CG Facilitator → coach. Tightly coupled with CG and CoBALT.

**Promise Tracker** (formalpromises.org) — BUILT
Full promise lifecycle app. State machine, customer relationships, onboarding, training, admin.
- Status: Standalone Rails 8.1 app with SQLite. Needs to be absorbed into the monolith.

**The Action Game** — HAS CODE
Team productivity and personal integrity. 30-minute action blocks (Commit → Focus → Review → Relax) with integrity scoring.
- Core domain: Players → Aktions, Teams → Roles → Projects, Interruptions, Challenges, Verbs, Insights
- Status: Detailed PRD exists (tag4-prd.md). Rails 7, 16 models, PostgreSQL.

### NICE TO HAVE

**Friends On Call** — Peer-to-peer support network. Declarations of availability. (Was "There's Some Call.")

**Authentic Embrace** — Dance and teaching dance.

**Authentic Dating Club** — Application-based dating community. Needs a team to run.

### NOT DOING NOW

**Authentic Poetry** — Poetry as duende practice. Connection to Liberation / Development / Duende triangle (Rob McNamara, Zak Stein).

**Before You Leave** — Support for people considering suicide. Radical honesty, not traditional crisis intervention. Sensitive, requires careful design.

**The Grey List** — Mediation for accused community leaders. Alternative to cancellation.

**Programmer Happiness Project** — TBD.

### SHARED TOOLS (cross-project)

**Yes DEAR** — Structured repair conversation: Declare, Explore impact, Amends, Recommit/Renegotiate. Connects to Promise Tracker (broken promises) and The Grey List (community repair).

**Missing Manual** (aka Frontloading Questions) — Structured self-disclosure. Answer questions, share with chosen people. Question set exists as a Google Sheet.

(More shared tools TBD — ask Mihai.)

## 4. Architecture (Decided)

**Single Rails 8 monolith with module namespacing.** Not engines.

- Sub-projects as namespaced modules: `app/models/connection_games/`, `app/controllers/action_game/`, etc.
- Multi-domain routing: hostname-based route constraints serve the right section
- One user account across all of OCL
- Progressive disclosure: users check interests to unlock sub-projects
- Shared concepts span projects (e.g., Promise Actions could connect Promise Tracker and Action Game)

## 5. What Exists Today

| Repo | Rails | Role |
|---|---|---|
| `one-connected-life/` | 7.0 (Jumpstart Pro) | Main app. Has some CG models, Action Game models, poems. Jumpstart provides auth/billing/admin. |
| `promise-tracker/` | 8.1 | Standalone. Full promise lifecycle. SQLite. |
| `the-action-game-4/` | 7.0 | Standalone. 16 models, detailed PRD. PostgreSQL. |
| `cgroup/` | ~5.0 | Old CG app. ERD, schema, 66 images, seed data. Reference only. |
| `connectiongames.org/` | — | Current CG website. |

## 6. Open Questions

- Which repo becomes the monolith base? (`promise-tracker` is Rails 8 but has no auth/billing; `one-connected-life` has Jumpstart but is Rails 7)
- Billing infrastructure: rebuild from scratch, use Pay gem, keep Jumpstart?
- Which sub-project to consolidate first?
- How much of the CG game logic needs to be in the app vs. just event management + marketing for the May workshops?
- Friends On Call scope — what's the MVP?
