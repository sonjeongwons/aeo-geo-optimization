---
name: feedback-multipc-git-sync
description: "Multi-PC workflow — git is the single source of truth; pull before, commit+push (incl. memory + HANDOFF) after"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: ff4bc712-38f1-4212-abc7-824793702d20
  modified: 2026-12-23T17:32:35.060Z
---

The owner works this project from MULTIPLE PCs synced via GitHub and wants a single, always-current source of truth across them.

**Why:** git carries code + in-repo docs, but NOT the Claude Code chat transcript (local, path-hash-keyed). So durable cross-PC context must live IN the repo.

**How to apply (every session, enforced by repo `CLAUDE.md`):**
- START: `git pull` on main; read repo `HANDOFF.md` + `.project-memory/MEMORY.md` to reload context.
- END (or after each finished unit of work):
  1. Update `HANDOFF.md`.
  2. Run `bash scripts/sync-memory.sh push`. This replaced the old blind
     `cp ~/.claude/.../memory/*.md .project-memory/` on 2026-12-24, because Codex now
     edits `.project-memory/` directly and a blind cp would overwrite its notes.
  3. `git add -A && commit`, then `git pull --rebase` and `git push origin main`,
     including HANDOFF and `.project-memory`.
- On a fresh PC: run `bash scripts/sync-memory.sh pull` after cloning. It seeds the
  local auto-memory from the repo.
- The literal chat scrollback does NOT transfer across PCs. HANDOFF.md is the bridge;
  keep it faithfully current.

The shared rules are now in the repo's `AGENTS.md`, which `CLAUDE.md` imports. Live
state is in `HANDOFF.md`. Related: [[feedback-codex-collaboration]],
[[project-aeo-geo-quality-overhaul]].
