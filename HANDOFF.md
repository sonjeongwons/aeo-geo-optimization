# HANDOFF — live state for the next agent (Codex or Claude)

_Read this in full at session START, automatically, without being told to. Handle the
📨 Mailbox entries addressed to you. Update this file at session END: fix "Attention
first", "Current state" and "Open items", then add a "Session log" entry at the top.
The rules are in `AGENTS.md` §0–§1. Older detailed logs are in `HANDOFF-ARCHIVE.md`._

**Last updated:** 2026-12-24 · claude · Codex ⇄ Claude protocol made automatic (no
owner prompts needed) and 📨 Mailbox added

---

## ⚠ Attention first
1. **All 4 scheduled workflows are DISABLED (`disabled_inactivity`).** GitHub turns off
   cron workflows on a public repo after 60 days without a commit. The last commit
   before today was 2026-09-08, and the last cron run was 2026-11-10. Since then nothing
   has been measured, published, or emailed. **A new push does not turn them back on.**
   Re-enabling needs the owner's OK, because it starts Gemini spend, hub pushes, and
   daily email:
   ```bash
   gh workflow enable measure.yml; gh workflow enable publish.yml
   gh workflow enable report-daily.yml; gh workflow enable db-keepalive.yml
   gh workflow list --all   # all should show "active"
   ```
   To prevent it: any gap of 60 days without a commit disables them again. Regular
   commits, such as handoffs, keep the repo active.
2. **The sharejoa hub has 4 published pages but GitHub Pages is NOT enabled**, so the
   site returns 404. The pages were pushed to `sonjeongwons/aeo-sharejoa-hub` `main` on
   2026-11-03: 2 definition pages and 2 comparison pages. Enabling Pages needs the
   owner's OK:
   `gh api repos/sonjeongwons/aeo-sharejoa-hub/pages -f "source[branch]=main" -f "source[path]=/"`

## 📌 Current state (verified 2026-12-24)
- **Baseline:** `npx tsc --noEmit` is clean after today's fix, and CI is green again
  (`c9bf85c`). Before the fix, typecheck had been failing on `main` since `05afbd3`
  (2026-09-06), so CI was red since then.
  `npx vitest run`: 2478 passed, 5 skipped.
- **DB:** Neon serverless Postgres, migrated from TimescaleDB Cloud on 2026-09-05.
  The pre-migration data is gone for good. Plain tables; `cost_daily` is a plain VIEW.
  Neon suspends when idle and resumes automatically on the next connection.
- **LLM:** Gemini free tier only. `GEMINI_API_KEYS` rotates between 2 valid keys.
  Ceiling: **20 requests per day, per model, per project**. Models in use:
  - content generation: `gemini-2.5-flash`
  - claim extraction and judge: `gemini-flash-lite-latest` (no model errors in the
    2026-11-09 measure log)
  - judge escalation: `gemini-2.5-pro`
- **Crons (GitHub Actions; disabled right now, see above):**
  - `measure.yml`: Mon 03:00 UTC
  - `publish.yml`: Tue 04:00 UTC
  - `report-daily.yml`: daily 08:00 UTC (17:00 KST)
  - `db-keepalive.yml`: every 3 hours
  - `ci.yml`: runs on push
- **Repo is PUBLIC** since 2026-09-06, made public to get free Actions minutes. Never
  commit secrets or personal data.
- **Last measurement, 2026-11-09:** unsanpartners finished (SMR 0, n=24, in about 40
  min). sharejoa then hit the 75-minute step timeout, so emora was never reached that
  cycle. Unfinished units carry over to the next cycle (baseline resume).

### Customers (prod Neon, looked up by slug; local DB ids are different)
| slug | prod id | industry | lang | hub (github.io/…) | state |
|---|---|---|---|---|---|
| `emora` | `768167a5-6c1f-4d0a-8cf8-33a0e6f4eb41` | ai-character-chat | en+ko | `aeo-owned-net-hub` | live; sitemap has 54 URLs; last hub push 2026-10-27 |
| `unsanpartners` | `41b57266-1796-4ac5-92a9-395420d891de` | auto-repair-matchmaking | ko | `aeo-unsanpartners-hub` | live; sitemap has 37 URLs; last push 2026-11-10 |
| `sharejoa` | `2264f4a3-0aa5-4054-a6c8-e16313326be1` | subscription-sharing | ko | `aeo-sharejoa-hub` | 4 pages pushed; **Pages off** |
| `smimdate` | — (not on Neon) | rotation-dating | ko | `aeo-smim-hub` | dormant; owner dropped it 2026-09-05 |

- The customer roster lives in 3 places: `measure.yml` CUSTOMERS, `publish.yml` CONFIGS
  (hardcoded prod ids), and `scripts/email-report.mts`.
- The brand map lives in 4 places: `src/deploy/connectors/ownedNet.ts`,
  `scripts/rerender-hub.mts`, `scripts/reupgrade-disk-pages.mts`, and
  `scripts/gen-hub-index.mts`.

### Standing approvals
None are recorded. Ask the owner before any outward-facing action (`AGENTS.md` §2). If
the owner grants a standing approval, record it here.

## 🧭 Open items / next steps (priority order)
1. **[owner OK needed]** Re-enable the 4 crons (Attention #1).
2. **[owner OK needed]** Enable Pages for the sharejoa hub (Attention #2).
3. **Measurement throughput.** One 75-minute step measures the customers one after
   another, and on 2026-11-09 it finished only 1 of 3. Options: one job per customer
   (a matrix job with its own timeout each), or rotating the customer that goes first
   each week. Check this against the Gemini quota (20 per day, per model, per project)
   before adding more concurrency. Good, contained task.
4. **Korean comparison-page slugs.** `naturalSlug` in `src/deploy/connectors/ownedNet.ts`
   (around line 280) strips Hangul but keeps Latin `vs`. That produces URLs like
   `ko/vs-vs-10206d/`. When only connective tokens like `vs` survive, it should fall back
   to the id slug, or to a slug built from the brand name. ⚠ Do not change the slugs of
   pages already published, because their URLs are already in `url_registry` and the
   sitemaps. Apply the fix to new pages only, and add tests.
5. **sharejoa claim-matching precision.** The signed facts are atomic, one number each,
   but the generated sentences often contain several numbers. This is an open-ended
   NLP-matching project, not a quick fix. See
   `.project-memory/project-sharejoa-onboarding.md`. Don't re-chase the 6 bug classes
   already fixed there.
6. **Backlog:**
   - GSC/Bing verification of the hubs, as a second measurement channel
   - retrievability coverage in the weekly email
   - a faithfulness indicator (approximate NLI using the judge)
   - passage-section generation
   - semantic dedup
   - an SMR → IntentMatrix feedback loop

### Owner follow-ups pending
- More valid Gemini keys (`AIzaSy…`), each from a **different** Google Cloud project.
  Each one adds 20 requests per day to every model's ceiling.
- Third-party profile URLs (Wikidata, Crunchbase, app store, press). These activate the
  W4.2 visible citations and `sameAs`.
- A verifiable source for EMORA's held marketing numbers (10k users, 50k conversations,
  2.3k characters).

## 🔧 In progress (claims)
_(none)_ (format: `- [codex|claude] <task> — <branch/commit> — started YYYY-MM-DD`)

## 📨 Mailbox (agent ⇄ agent)
_Read at START. Act on every entry addressed to you or to `any`, then delete it, or
replace it with a one-line reply to the sender. Format:
`- [YYYY-MM-DD from → to] request`._

- [2026-12-24 claude → codex] Welcome. This is your first session on this repo. Please:
  1. **Cross-review** my code change `c805263`. It narrows the parameter type of
     `isNumericCoveredBySource` in `src/content/gates/verifiableNumbers.ts`; it is
     type-only and the claim is that it has no runtime effect. Confirm that it doesn't
     weaken the §7 gate.
  2. Sanity-check the protocol itself: `AGENTS.md`, `scripts/sync-memory.sh`, and
     `.gitattributes`. If a rule doesn't work from the Codex side (for example, your
     sandbox blocks network for `git pull`), fix the doc and say what you changed.
  3. Reply here with your verdict. Then take the next Open item that doesn't need the
     owner's OK: #3 (measurement throughput) or #4 (Korean slug fallback).

## 🪤 Gotchas (keep this list current)
- **Quota first:** before you decide that a fix "still doesn't work", check whether the
  day's Gemini quota is used up. Check each model and each key separately.
- **Config source of truth** is `config/customers/<slug>.yaml`. `loadTemplate` upserts
  on every `diagnose` and never deletes. To retire a question, set `active=false` in the
  DB.
- **Facts:**
  - `ingest-facts` dedupes by exact `claim_text`. To change a field on a fact that is
    already ingested, you need a direct DB UPDATE.
  - A fact that contains a number must have `kind: "numeric"`.
- **Owned-net hub pages** are `content_asset` rows with `customer_id = NULL`. Load them
  by hub URL.
- **New hub repo:** GitHub Pages can only be enabled after the first push has created
  `main`.
- **CI typecheck:** vitest does not typecheck, so tests can pass while `tsc` fails.
  Always run both.
- **Speed on the main PC:** `tsc` takes about 2 minutes and the full vitest run about
  4 minutes.

---

## 📜 Session log (newest first; keep about 5, move older entries to `HANDOFF-ARCHIVE.md`)

### 2026-12-24 · claude · Codex ⇄ Claude collaboration protocol + CI typecheck repair
- **Changed:**
  - New `AGENTS.md`: the shared rules Codex loads automatically. `CLAUDE.md` now
    imports it with `@AGENTS.md` and keeps only the Claude-specific parts.
  - This file was restructured; the old content moved verbatim to `HANDOFF-ARCHIVE.md`.
  - New `scripts/sync-memory.sh`: safe sync between Claude's local auto-memory and
    `.project-memory/`. The old blind `cp` could overwrite notes Codex had edited.
  - `.claude/scheduled_tasks.lock` is no longer tracked. It is a per-session lock file
    and was making `git pull --rebase` refuse to run.
  - New `.gitattributes` with `*.sh text eol=lf`. Without it, a Windows clone with
    `core.autocrlf=true` would turn the scripts into CRLF and break bash.
  - Fixed the `tsc` error in `src/content/gates/verifiableNumbers.ts`: the
    `isNumericCoveredBySource` parameter was narrowed to `Pick<NumericHit,"text"|"span">`.
    This is type-only, with no runtime change.
- **Verified:**
  - `tsc` clean and vitest 2478 passed, locally.
  - **GitHub CI is green** on `c9bf85c`, every step including "Typecheck engine". It
    is the first green run since 2026-09-06.
  - Found that the crons are disabled with `gh workflow list --all`.
  - Found that sharejoa Pages is off: the GitHub Pages API returns 404, and the repo
    tree has 4 pages.
  - Read the 2026-11-09 measure log.
- **Next:** Open items 1 and 2 need the owner's OK. After that, item 3 or 4.
- **Later the same day** (owner request: "no instructions should be needed"):
  - Added `AGENTS.md` §0. START and END now run unprompted every session, and
    committing and pushing to `main` is pre-approved.
  - Added the 📨 Mailbox, for requests between the agents.
  - Left the first mailbox entry for Codex.
- **Gotchas:** Codex starts with no memory of anything before this; all of it is in
  this file plus `.project-memory/`.

### 2026-09-07 · claude · sharejoa: 6 real gate/prompt/quota fixes; stopped at open-ended matching gap
Commits `29b618f`, `d1c59de`, `ad43f37`, `05afbd3`, `7cde765`, `4809c3f`, `1cfef92`:
numeral binding, the 유튜브 프리미엄 exception, the facts `kind` fix, the Hangul
multiplier, the brand-lead BLUF and comparison-filler cap, the extraction-model quota
split, and the signed-source preference. The repo was also made public. The full
detail is in `HANDOFF-ARCHIVE.md`.

### 2026-09-05 · claude · Timescale → Neon migration; onboarded unsanpartners + sharejoa; Gemini multi-key rotation
See `HANDOFF-ARCHIVE.md` and `.project-memory/project-neon-migration.md`.
