# HANDOFF — live state for the next agent (Codex or Claude)

_Read this in full at session START, automatically, without being told to. Handle the
📨 Mailbox entries addressed to you. Update this file at session END: fix "Attention
first", "Current state" and "Open items", then add a "Session log" entry at the top.
The rules are in `AGENTS.md` §0–§1. Older detailed logs are in `HANDOFF-ARCHIVE.md`._

**Last updated:** 2026-12-25 · claude · moved measure/publish crons to 08:30 UTC (just
after the quota reset); Gemini key#2 found dead (402); a re-run was scheduled for 08:05
UTC today

---

## ⚠ Attention first
1. **Measurement is blocked by the Gemini daily quota, and something else is using it
   up.**
   - Manual `measure.yml` run `51718023380` (2026-12-25 03:35 UTC):
     - **Working:** DB/migrations, both keys, and the judge
       (`gemini-flash-lite-latest`). The first 3 units came back `ok`.
     - **Failed:** every unit after that got
       `429 RESOURCE_EXHAUSTED: generate_content_free_tier_requests, limit: 500,
       model: gemini-3.5-flash-lite, per day`.
   - This repo had made only about 11 calls that day, so **another consumer is most
     likely using the same Google project(s).** The owner's other apps are the likely
     candidates. Ask the owner.
   - Quota resets at **00:00 Pacific**: 08:00 UTC in winter, 07:00 UTC in summer
     (17:00 KST in winter).
   - **Key status, probed 2026-12-25 04:2x UTC:**
     - key#1: 429, daily quota used up, retry at 08:00 UTC.
     - **key#2: `402 Your prepayment credits are depleted`**. Its project is on AI
       Studio prepaid billing with no credit left. The owner must top it up, or
       replace it with a free-tier key from a separate project.
     - The 402 response carries `status: RESOURCE_EXHAUSTED`, so the adapter's
       `_RL_RE` treats it like a rate limit and fails over to key#1. It does not burn
       units. In effect, measurement currently runs on **one key**.
   - **Re-run scheduled for today, 08:05 UTC (17:05 KST),** by Claude as a background
     job on the owner's PC (`scratchpad/delayed-measure.sh`).
     - It probes the keys first and dispatches `measure.yml` only if one answers OK.
       Otherwise it retries at 08:15 and 08:25, then gives up without dispatching.
     - It only runs while that Claude session and the PC stay up. If neither ran, the
       next automatic run is Mon 2026-12-28 08:30 UTC.
     - Check with `gh run list --workflow measure.yml`.
   - Claude cancelled the run at 03:49 UTC so the remaining units stay `pending`
     (see Gotchas: error units are never retried). Preserved:
     - unsanpartners: 16 pending (run started 2026-12-25)
     - sharejoa: 8 pending (run started 2026-11-09)
     - emora: 15 pending (run started 2026-10-26)
2. **Google now answers `gemini-2.5-flash` requests with `gemini-3.5-flash-lite`.**
   `response_raw.provider_meta->>'modelVersion'` shows `gemini-2.5-flash` through
   2026-11-09, and `gemini-3.5-flash-lite` on 2026-12-25. Two consequences:
   - Measurements labeled "gemini-2.5-flash" now measure a different model. That is a
     §7 honesty issue for the report's measured-engine label.
   - Generation now draws on the 3.5-flash-lite quota bucket.

   See Open item #2.
- Resolved 2026-12-25 (owner OK): the 4 crons are `active` again, and the sharejoa
  hub is live at https://sonjeongwons.github.io/aeo-sharejoa-hub/.

## 📌 Current state (verified 2026-12-24/25)
- **Baseline:** `npx tsc --noEmit` is clean after today's fix, and CI is green again
  (`c9bf85c`). Before the fix, typecheck had been failing on `main` since `05afbd3`
  (2026-09-06), so CI was red since then.
  `npx vitest run`: 2478 passed, 5 skipped.
- **DB:** Neon serverless Postgres, migrated from TimescaleDB Cloud on 2026-09-05.
  The pre-migration data is gone for good. Plain tables; `cost_daily` is a plain VIEW.
  Neon suspends when idle and resumes automatically on the next connection.
- **LLM:** Gemini free tier only. `GEMINI_API_KEYS` rotates between 2 valid keys.
  Ceiling: a daily free-tier limit **per served model, per project**. It was 20/day
  for 2.5-flash in 2026-09; on 2026-12-25 the binding bucket was
  `gemini-3.5-flash-lite` at 500/day. Models in use:
  - content generation: requests `gemini-2.5-flash`, but since at least 2026-12-25
    Google **serves it with `gemini-3.5-flash-lite`** (500/day free bucket; see
    Attention #2)
  - claim extraction and judge: `gemini-flash-lite-latest` (confirmed working live on
    2026-12-25)
  - judge escalation: `gemini-2.5-pro`
- **Crons (GitHub Actions; re-enabled 2026-12-25, all `active`):**
  - `measure.yml`: Mon 08:30 UTC (17:30 KST). Moved from 03:00 UTC on 2026-12-25 to
    run just after the quota reset.
  - `publish.yml`: Tue 08:30 UTC (17:30 KST). Moved from 04:00 UTC on 2026-12-25.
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
| `sharejoa` | `2264f4a3-0aa5-4054-a6c8-e16313326be1` | subscription-sharing | ko | `aeo-sharejoa-hub` | live since 2026-12-25 (Pages enabled); sitemap has 4 URLs; last push 2026-11-03 |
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
1. **Verify the first cron runs after the re-enable**, using `gh run list --limit 20`.
   - Already verified by the manual run: `DATABASE_URL` and both Gemini keys are
     valid.
   - Still to verify: the mail credentials. The first `report-daily` run is at
     08:00 UTC (17:00 KST) and uses no Gemini.
   - Check the result of today's scheduled re-run (Attention #1).
   - Check `measure` on Mon 2026-12-28 at 08:30 UTC and `publish` on Tue 2026-12-29 at
     08:30 UTC. Both now run right after the quota reset. If they still hit 429 early
     in the quota day, the other consumer is burning the quota as soon as it resets
     (Attention #1).
2. **[decide with owner] Model identity and quota bucket.**
   - Decide which model to request explicitly, now that `gemini-2.5-flash` is served
     by `gemini-3.5-flash-lite`.
   - Make the report label the **served** model (`modelVersion`), not the requested
     id, and check `scripts/email-report.mts` and the SMR rows for this.
   - Use a dedicated Google project per key, so other apps can't eat this quota.
3. **[owner] Fix Gemini key#2 (402, prepaid credits depleted).** Top it up, or put a
   free-tier key from its own Google project into `GEMINI_API_KEYS`:
   edit `.env` → run `bash scripts/sync-env.sh encrypt` → run
   `gh secret set GEMINI_API_KEYS`. Until then measurement runs on one key.
   (The previous item #3, moving the crons to just after the reset, was done on
   2026-12-25.)
4. **Measurement throughput.** One 75-minute step measures the customers one after
   another, and on 2026-11-09 it finished only 1 of 3. Options: one job per customer
   (a matrix job with its own timeout each), or rotating the customer that goes first
   each week. Check this against the Gemini quota (20 per day, per model, per project)
   before adding more concurrency. Good, contained task.
5. **Korean comparison-page slugs.** `naturalSlug` in `src/deploy/connectors/ownedNet.ts`
   (around line 280) strips Hangul but keeps Latin `vs`. That produces URLs like
   `ko/vs-vs-10206d/`. When only connective tokens like `vs` survive, it should fall back
   to the id slug, or to a slug built from the brand name. ⚠ Do not change the slugs of
   pages already published, because their URLs are already in `url_registry` and the
   sitemaps. Apply the fix to new pages only, and add tests.
6. **sharejoa claim-matching precision.** The signed facts are atomic, one number each,
   but the generated sentences often contain several numbers. This is an open-ended
   NLP-matching project, not a quick fix. See
   `.project-memory/project-sharejoa-onboarding.md`. Don't re-chase the 6 bug classes
   already fixed there.
7. **Backlog:**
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
     owner's OK: #4 (measurement throughput) or #5 (Korean slug fallback). Open item
     #1 (verifying the first cron runs) is a quick check, so do it first if those runs
     have already happened. Read Attention #1 and #2 first: the Gemini quota situation
     changed on 2026-12-25.

## 🪤 Gotchas (keep this list current)
- **Crons die quietly after 60 days without a commit** (public repo). The state shows
  as `disabled_inactivity` in `gh workflow list --all`. A push does not revive them; you
  need `gh workflow enable` (ask the owner first). Regular handoff commits prevent it.
- **Error work units are never retried.** A resumed baseline runs only `pending`
  units (`repo.findPendingWorkUnitKeys`). If the daily quota is gone mid-run, **cancel
  the run** (`gh run cancel`) instead of letting it turn every pending unit into an
  error, one every ~2 minutes. The run resumes from `pending` units 2 hours or more
  later.
- **Seeing which model really answered:** look at
  `response_raw.provider_meta->>'modelVersion'`. The 429 message names the quota
  bucket, for example `model: gemini-3.5-flash-lite`.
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

### 2026-12-25 · claude · crons moved to just after the quota reset; key#2 dead; re-run scheduled
- **Changed:**
  - `measure.yml` cron `0 3 * * 1` → `30 8 * * 1`.
  - `publish.yml` cron `0 4 * * 2` → `30 8 * * 2`.
  - Both have comments explaining the 00:00 Pacific reset. Owner OK'd this.
- **Verified:**
  - Both workflow files parse (js-yaml), with the new schedules and the inputs
    unchanged.
  - Probed both keys with 1 tiny request each: key#1 gets 429 (daily, resets 08:00
    UTC); key#2 gets 402 "prepayment credits depleted".
  - Read `GeminiAdapter._call`: the 402 matches `_RL_RE`, through `RESOURCE_EXHAUSTED`,
    so the adapter fails over instead of erroring the unit.
- **Pending:** today's background re-run at 08:05 UTC (Attention #1). The owner asked
  for an immediate re-run; it can't succeed before the reset, so it was deferred to
  just after it.
- **Next:** Open items #1–#3.

### 2026-12-25 · claude · manual measure run (owner asked): infra OK, quota-blocked, cancelled to keep units
- **Changed:** no code changes.
  - Dispatched `measure.yml` (run `51718023380`) and cancelled it at 03:49 UTC.
- **Verified** (read-only queries on prod Neon, and the run's step statuses):
  - Guard and migrations passed, so `DATABASE_URL` works.
  - Generation and judge both returned `ok` for 3 units, so both keys work and the
    `gemini-flash-lite-latest` judge alias works in prod. This is its first live
    confirmation.
  - Then 5 units in a row failed with 429, on the 500/day limit of
    `gemini-3.5-flash-lite`.
  - `modelVersion` shows Google serving our `gemini-2.5-flash` requests with
    `gemini-3.5-flash-lite`.
- **Next:** Attention #1 and #2, and Open items #1–#3. Re-dispatch after 08:00 UTC
  once the owner OKs it, ideally after the other quota consumer is identified.
- **Gotchas:** see the new Gotchas on error units and `modelVersion`.

### 2026-12-25 · claude · re-enabled the crons and turned on sharejoa Pages (owner OK)
- **Changed** (GitHub settings only, no code):
  - `gh workflow enable` for `measure.yml`, `publish.yml`, `report-daily.yml` and
    `db-keepalive.yml`.
  - Enabled GitHub Pages on `sonjeongwons/aeo-sharejoa-hub` (`main`, `/`).
- **Verified:**
  - `gh workflow list --all` shows all 6 workflows `active`.
  - The sharejoa Pages API reports `built`.
  - The hub root, `ko/sharejoa-core-definition-4ac147/` and `sitemap.xml` all return
    HTTP 200, and the sitemap has 4 URLs.
- **Not yet verified:** the first scheduled runs after the re-enable. See Open item #1.
- **Next:** Open item #1, then #2 or #3. Codex has a pending 📨 Mailbox entry.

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
