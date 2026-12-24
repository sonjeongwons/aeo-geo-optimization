---
name: feedback-codex-collaboration
description: Owner directive (2026-12-24) — Claude and OpenAI Codex co-develop this repo in turns; git pull/push + AGENTS.md/HANDOFF.md are the only handoff channel
metadata:
  node_type: memory
  type: feedback
  originSessionId: 301efca5-76fe-41dd-b141-0c1710a43f4d
  modified: 2026-12-24T00:45:12.281Z
---

On 2026-12-24 the owner said they will now code with **OpenAI Codex and Claude together**.
Each agent must `git pull` at the start of every session and continue from the
up-to-date handoff in the repo. The agents take turns and can't see each other's chats.

**Why:** Git (`main`) is the only channel between the two agents, and between PCs. If a
session doesn't push its state, or doesn't pull first, the next agent works on stale
context.

**How to apply:**
- `AGENTS.md` at the repo root holds the shared rules for both agents. Codex loads it
  automatically; Claude loads it via `CLAUDE.md`'s `@AGENTS.md` import. The rules cover:
  - the START/DURING/END protocol
  - collaboration rules: no force-push, don't silently undo the other agent's work,
    never run both agents in one folder at once
  - project facts and the §0/§7 constraints
  - the memory note format
- **START:** `git pull --rebase`, then `bash scripts/sync-memory.sh pull`, then read
  `HANDOFF.md` and `.project-memory/`. Then **cross-review Codex's commits since the
  last session**. This is the owner's adversarial cross-checking preference
  ([[feedback-workflow-model-split]]).
- **END:**
  1. Update `HANDOFF.md`: fix "Attention first", "Current state" and "Open items", and
     add a new entry at the top of "Session log": `### date · claude · summary`.
  2. Run `bash scripts/sync-memory.sh push`.
  3. Commit, then `git pull --rebase`, then push.
- Codex writes memory notes directly into `.project-memory/`. This is why Claude must
  never blind-`cp` its local memory over the repo copy.
- Commit trailer: Codex uses `Agent: codex`, and Claude keeps its Co-Authored-By trailer.
- **The owner will NOT prompt for any of this** (said explicitly on 2026-12-24: "no
  future instructions, they should do it on their own"). Run START on the first message
  of every session and END before the final reply of any request that changed files.
  Committing and pushing to `main` is pre-approved; don't ask. Outward-facing actions
  (workflow enable, Pages, secrets, prod DB, hub push, email) still need the owner's OK.
  The rules are codified in `AGENTS.md` §0.
- **Cross-sharing:** use the 📨 Mailbox in `HANDOFF.md`
  (`- [date from → to] request`). Handle entries addressed to `claude` or `any` at
  START, then delete them or reply.
- Supersedes the older blind-cp mirroring in [[feedback-multipc-git-sync]].
