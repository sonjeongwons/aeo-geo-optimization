---
name: reference-actions-cron-inactivity
description: "GitHub auto-disables this public repo's cron workflows after 60 days without commits (happened ~2026-11-10); a push does NOT re-enable them"
metadata:
  node_type: memory
  type: reference
  originSessionId: 301efca5-76fe-41dd-b141-0c1710a43f4d
  modified: 2026-12-25T01:14:10.134Z
---

GitHub disables `schedule:` workflows on a **public** repo when the repo has had no
commits for 60 days. This repo has been public since 2026-09-06
([[project-github-actions-billing]]).

**What happened:**
- The last commit was 2026-09-08 and the last cron run was 2026-11-10.
- On 2026-12-24, `gh workflow list --all` showed `measure.yml`, `publish.yml`,
  `report-daily.yml` and `db-keepalive.yml` all as `disabled_inactivity`.
  `ci.yml` (runs on push) and `deploy.yml` stayed active.
- For about 6 weeks there was no measuring, publishing or email. Nothing errored, so
  nobody noticed.

**How to apply:**
- To check: `gh workflow list --all`. Do this at session START whenever the last
  `gh run list` entry is old.
- To fix: `gh workflow enable <file>` for each workflow, after the owner OKs it, since
  it restarts Gemini spend, hub pushes and email. **A new push does not re-enable
  them.** They have to be enabled explicitly.
- To prevent: keep committing at least once every 60 days. The regular Codex/Claude
  handoff commits ([[feedback-codex-collaboration]]) do this.
- A green `gh run list` can be misleading: no runs at all is a failure mode too.

**Resolved 2026-12-25:** with the owner's OK, all 4 were re-enabled via
`gh workflow enable`, and `gh workflow list --all` showed every workflow `active`. The
first scheduled runs afterwards still had to be checked, since secrets may have
expired during the 6 weeks the crons were idle.
