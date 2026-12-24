# CLAUDE.md — Claude Code instructions (auto-loaded every session, every PC)

@AGENTS.md

The rules shared by **all** agents on this repo (OpenAI Codex and Claude Code) are in
`AGENTS.md`, imported above. That covers the session protocol, collaboration rules,
project facts, hard constraints (§0 / §7 / secrets), and commands. Live state is in
`HANDOFF.md`. This file adds only what is specific to Claude Code.

## Claude-only additions to the session protocol
Like everything in `AGENTS.md` §0, these steps run **automatically, unprompted**: the
owner will not remind you.

Claude's auto-memory lives outside the repo, in
`~/.claude/projects/<path-key>/memory/`, keyed by the local path, so it does not travel
between PCs. The portable copy is `.project-memory/`, and Codex edits that copy
directly. So:
- **START**, right after `git pull --rebase`: run `bash scripts/sync-memory.sh pull`.
  This copies into your local auto-memory any notes that Codex or another PC wrote in
  `.project-memory/`.
- **END**, before committing: run `bash scripts/sync-memory.sh push`. This copies the
  notes you wrote this session into `.project-memory/`.
  - If the script prints `WARN` (both sides changed the same note), merge that file
    by hand.
  - **Never use a blind `cp`**: it overwrites the other agent's edits.
- To delete a memory note, remove it in **both** places, including both `MEMORY.md`
  index lines.
- At START, review Codex's commits (`AGENTS.md` §1, step 5) properly. This is the
  owner's standing request for adversarial cross-checking, so don't rubber-stamp it.
- At START, also handle the 📨 Mailbox entries in `HANDOFF.md` that are addressed to
  `claude` or `any`.

## Owner's standing working-style preferences
- Run cross-checking (adversarial) reviews on risky changes. When you orchestrate
  workflows or subagents, use **Opus** for design, judging, and verification, and
  **Sonnet** for implementation.
- Commit and test every change. `tsc` and `vitest` must both be green, because vitest
  alone does not typecheck.
