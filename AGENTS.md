# AGENTS.md — shared rules for every coding agent on this repo

> **소유자용 요약 (Korean summary for the owner):** Codex와 Claude는 이 파일을 세션마다
> 자동으로 읽습니다. 따로 지시하지 않아도 두 에이전트 모두 아래 순서로 움직입니다.
> - 시작할 때: `git pull` → `HANDOFF.md` 읽기 → 📨 Mailbox(상대에게 남긴 요청) 처리 → 상대의 최근 커밋 교차검토
> - 끝날 때: `HANDOFF.md` 갱신 → commit → push
>
> 상대 에이전트에게 부탁할 일은 `HANDOFF.md`의 📨 Mailbox에 남기고, 다음 에이전트가 받아서 처리합니다.

This repo is built by the owner together with **two AI coding agents that take turns:
OpenAI Codex and Anthropic Claude Code**, sometimes from different PCs. Neither agent
can see the other's chat. **Git (`main` on GitHub) is the only channel between them.**
Anything the next agent needs must be in the repo by the time you push.

- Codex loads this file automatically. Claude Code loads it through `CLAUDE.md` (`@AGENTS.md`).
- Read in this order: **this file** (rules) → **`HANDOFF.md`** (live state, open items,
  latest session log) → **`.project-memory/`** (durable knowledge, one fact per file)
  → code + tests.
- `HANDOFF-ARCHIVE.md` holds older, detailed session logs. Read it only when a task
  touches that history.

---

## 0. ⚡ This runs automatically. The owner gives NO instructions about it

The owner will **not** tell you to pull, read the handoff, check the mailbox,
cross-review, update the handoff, or push. This file is a set of standing orders for
every session, whatever the owner's first message is about.

| When | What you do, unprompted |
|---|---|
| **First message of every session**, before you answer or change anything, even if it's a one-line question | Run **START** (§1) |
| **Before each new task** in a long session | Run `git pull --rebase origin main`. The other agent may have pushed in the meantime. |
| **Before your final reply to any request in which you changed files** | Run **END** (§1): update the handoff, save memory, commit, `pull --rebase`, push |
| **When you learn something the other agent needs** (a decision, a trap, a request) | Write it in `HANDOFF.md` (or the 📨 Mailbox) and push it right away, even mid-session |

- **The owner has pre-approved** committing and pushing your own work and the handoff
  docs to `main`. Don't ask "should I commit/push?"; do it. That is how the other agent
  sees your work. Everything on the "ask the owner first" list in §2 still needs the
  owner's OK.
- If START or END cannot finish (no network, a conflict you can't resolve, tests that
  were already failing), say so in one line in your reply and carry on with what you can.
- Report START/END in one line at most, for example: "Pulled 2 new commits from codex;
  handoff updated and pushed." Don't narrate the protocol.

## 1. Session protocol (the steps §0 triggers)

### START
1. `git status`. If the tree has changes you did not make, **stop and tell the owner**:
   the other agent may still be working in this same folder.
2. `git pull --rebase origin main`
3. Read `HANDOFF.md` in full: "Attention first", "Current state", "Open items",
   "In progress", **"📨 Mailbox"**, and the newest "Session log" entries.
   For every mailbox entry addressed to you (or to `any`), act on it now: do it, answer
   it, or explain why not. Then delete the entry, or replace it with a one-line reply
   to the sender.
4. Read `.project-memory/MEMORY.md`, then open the notes that relate to your task.
5. **Cross-review** the other agent's commits since the last session
   (`git log --oneline -15`, then `git show <sha>` on anything risky). "Risky" means
   §7 honesty gates (`src/content/gates/`, `src/guardrails/`, `src/content/claim*`),
   DB migrations or prod-data scripts, `.github/workflows/`, the publish pipeline, and
   secrets handling. Fix what is wrong, or record it under "Open items" with evidence.
   The owner wants agents to check each other's work, not to trust it.
6. Baseline: before your **first code change** of the session, run `npx tsc --noEmit`
   and `npx vitest run`. Write down any failures **before** you change anything, so the
   next agent knows whether you caused them. Skip this step for questions or doc-only
   work; together the two checks take about 6 minutes on the main PC.
7. If the task may take more than one session, or the other agent may run at the same
   time, claim it: add a line under "In progress" in `HANDOFF.md`, commit, and push
   right away.

### DURING
- Work in small, logical commits. Each commit has `tsc` clean and the tests passing.
- Use the existing commit style: `fix(claims): …`, `feat(publish): …`, `docs(handoff): …`.
  End each message with a trailer that names the agent:
  - Codex: `Agent: codex`
  - Claude: its `Co-Authored-By: Claude …` trailer
- Push after each finished unit of work, so the other agent never pulls stale state.

### END (or whenever you stop, even if the work is unfinished)
1. **Update `HANDOFF.md`:**
   - Edit "Attention first", "Current state" and "Open items" so they are true *now*:
     remove what is done, add what is new.
   - Add a new entry at the top of "Session log":
     `### YYYY-MM-DD · codex|claude · <one-line summary>`, followed by short bullets
     for **Changed** (commit SHAs), **Verified** (how: tests, live run, or not verified),
     **Next**, and **Gotchas**.
   - Keep only the newest ~5 log entries. Move older ones to the top of
     `HANDOFF-ARCHIVE.md`.
   - Clear your line under "In progress", or mark it as paused with a reason.
2. **Durable knowledge → `.project-memory/`** (see §5 for the format). Update an existing
   note instead of adding a duplicate.
3. Run `npx tsc --noEmit && npx vitest run` and make sure both pass. If something still
   fails, write that in the log entry. You can skip this step if you changed only `.md`
   files.
4. Commit and push:
   ```bash
   git status                       # make sure no .env / .env.passphrase / plaintext secret is staged
   git add -A && git commit -m "docs(handoff): …"
   git pull --rebase origin main    # on HANDOFF.md / MEMORY.md conflicts, KEEP BOTH sides' entries
   npx vitest run                   # again, if the rebase pulled in code
   git push origin main
   ```
5. Tell the owner in one or two lines what you did and what comes next.

---

## 2. Collaboration rules (Codex ⇄ Claude)
- **Share work through the 📨 Mailbox** in `HANDOFF.md`. Use it to ask the other agent
  for something: "review commit X", "continue Y from step 3", "don't touch Z, I'm
  mid-refactor", or a question. Format:
  `- [YYYY-MM-DD claude → codex] <request>`. Address it to `any` for whichever agent
  comes next. Keep each entry concrete: what to do, where, and why.
- **Never rewrite shared history:** no force-push, and no amending or rebasing commits
  that are already pushed.
- **Don't silently undo the other agent's work.** If you disagree with a change, write
  why and your evidence in `HANDOFF.md`, or ask the owner. Then change it.
- **Never run both agents in the same folder at the same time.** If they must run in
  parallel, each uses its own clone, both rebase onto `main`, and both claim their
  tasks under "In progress".
- **Report honestly:** say whether something was verified live, verified only by tests,
  or not verified at all. Never write "fixed" for something you only believe is fixed.
- **Ask the owner first** before any outward-facing or hard-to-undo action, unless
  `HANDOFF.md` records standing approval for it. That includes `gh workflow run` or
  `enable`, turning on GitHub Pages, `gh secret set`, writing to the prod DB, pushing
  to the hub repos, sending email, and changing repo visibility. Several of these spend
  the tiny Gemini quota (see §3).
- Follow the owner's language: reply in Korean when the owner writes in Korean. Docs
  in the repo stay in English, the existing convention. The owner-facing Korean summary
  at the top of this file is the one exception.

---

## 3. Project at a glance
- **Product:** an off-site AEO/GEO service. It generates citable, honest content about
  a customer, publishes it to owned GitHub Pages "hubs", and measures
  Share-of-Model-Recall (SMR: mention ⊇ citation ⊇ recommendation) in AI answer engines.
- **Stack:** TypeScript on Node 22 ESM (NodeNext, `.js` import specifiers,
  `exactOptionalPropertyTypes`), PostgreSQL (**Neon**, serverless) with Kysely and
  node-pg-migrate, vitest, and a Next.js 15 dashboard in `apps/web`. Google Gemini on
  the free tier is the only real LLM provider; the other providers are
  `NOT_CONFIGURED` stubs.
- **Automation is GitHub Actions cron, not an agent:** `measure.yml` (Mon), `publish.yml`
  (Tue), `report-daily.yml` (daily email), `db-keepalive.yml` (every 3h).
  ⚠ GitHub disables these crons when the public repo has no commits for 60 days. Check
  `gh workflow list --all` (see `HANDOFF.md`).
- **Gemini quota is tiny:** 20 requests per day, per model, per Google Cloud project.
  `GEMINI_API_KEYS` (comma-separated) rotates across keys from different projects.
  When a fix seems not to work, first check whether that day's quota is used up.
- **Customers:** see the table in `HANDOFF.md` ("Current state"). Always look a customer
  up by **slug** on the target DB. Local DB ids differ from prod ids, so never copy an
  id between them. Customer config source of truth: `config/customers/<slug>.yaml` and
  `<slug>-facts.json`.
- **Repo is PUBLIC.** Everything you commit, including commit messages, is world-readable.

## 4. Hard constraints (non-negotiable)
- **§0 OFF-SITE ONLY.** Never scrape or represent competitor domains. Touch the
  customer's own domain only when the owner explicitly directs it.
- **§7 HONESTY.** Make only verifiable, sourced claims. No superlatives and no
  fabrication. Every claim must be bound to a source (claim ⊆ source). Unverifiable
  numbers carry legal risk under 표시광고법 (Korea's Fair Labeling and Advertising Act).
  **Never weaken a gate to make content pass**: fix the matching, the data, or the
  prompt instead. A gate change may only make it *more* correct, and it needs tests on
  both sides: real violations must still be blocked.
- **Secrets:** never echo, log, or commit tokens or keys. `.env` and `.env.passphrase`
  are gitignored. `.env` travels between PCs only encrypted, as `secrets/env.enc`:
  `bash scripts/sync-env.sh encrypt` after editing `.env`, and
  `bash scripts/sync-env.sh decrypt` on another PC (the passphrase goes in
  `.env.passphrase`). If a secret ever gets exposed, **rotate** it.

## 5. Shared memory format (`.project-memory/`)
One fact per file, named `<type>-<slug>.md`, with this frontmatter:
```markdown
---
name: <short-kebab-case-slug>
description: <one line, used to judge relevance>
metadata:
  type: user | feedback | project | reference
---
<the fact; for feedback/project add **Why:** and **How to apply:** lines. Link related notes with [[their-name]].>
```
Then add one line to `.project-memory/MEMORY.md`: `- [Title](file.md) — hook`.
- Save what the code and git history do **not** record: the owner's decisions and
  preferences, root causes, traps, prod facts, external constraints.
- Put dates in absolute form (`2026-12-24`, not "yesterday").
- To delete a note, remove both the file and its index line. (Claude also keeps a local
  copy, so it removes that too; see `CLAUDE.md`.)

## 6. Commands
```bash
npx tsc --noEmit                 # typecheck (must be clean)
npx vitest run                   # full test suite (must pass)
npm run migrate                  # DB migrations (idempotent)
npx tsx src/cli/diagnose.ts --customer <slug>          # upsert customer rows from config yaml
npx tsx scripts/ingest-facts.mts config/customers/<slug>-facts.json
npx tsx scripts/setup-<slug>-template.mts               # industry template + brief snapshot
npx tsx scripts/score-retrievability.mts --customer <slug> --lang <ko|en>
gh workflow list --all           # check cron state (look for disabled_inactivity)
gh run list --limit 20           # recent cloud runs
```
Adding a customer means editing the roster in 3 places (`measure.yml` CUSTOMERS,
`publish.yml` CONFIGS, `scripts/email-report.mts`) and the brand map in 4 places
(`src/deploy/connectors/ownedNet.ts`, `scripts/rerender-hub.mts`,
`scripts/reupgrade-disk-pages.mts`, `scripts/gen-hub-index.mts`).

## 7. Agent-specific notes
### Codex
- You have no separate auto-memory. Write durable notes **directly** into
  `.project-memory/`. `HANDOFF.md` is your working log.
- `git pull/push`, `gh`, and `npm`/`npx` need network access. If the sandbox blocks
  them, ask the owner to approve the command or to run Codex with network access. Do
  **not** skip the START pull or the END push: without them the other agent works on
  stale state.
- The main PC runs Windows. Run `scripts/*.sh` with Git Bash (`bash scripts/…`).
  The `.mts`/`.ts` scripts run with `npx tsx`.
- The owner's standing preference is cross-checked, adversarial verification of risky
  changes. Before you commit a risky change, re-check it yourself as a skeptical
  reviewer would, and list it in the log entry so Claude reviews it at its next START.

### Claude Code
- Claude-specific additions (auto-memory sync, model split) are in `CLAUDE.md`.
