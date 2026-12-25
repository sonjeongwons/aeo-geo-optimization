# Memory Index

- [Project: AEO/GEO Phase 0](project-aeo-geo-phase0.md) — what we're building, stack/DB/key decisions
- [Design reference: gpto.kr](ref-gpto-design.md) — feature/constraint + future-UI benchmark
- [Working style: workflows + model split](feedback-workflow-model-split.md) — always run cross-checking workflows; Opus=design, Sonnet=code
- [Project: SMIM hub](project-smim-hub.md) — 2nd customer, live smim-branded GitHub Pages hub + publish flow
- [Reference: Korean claim binding](reference-korean-claim-binding.md) — CJK tokenizer/stem fix; numeral gap now fixed, see reference-verifiable-numbers-gate-fix
- [Reference: verifiableNumbersGate fix](reference-verifiable-numbers-gate-fix.md) — 2026-09-06: cheap gates checked ctx.claimSources, not empty asset.claims; 유튜브 프리미엄 exception; facts.json numeric-kind lesson
- [Project: AEO/GEO quality overhaul](project-aeo-geo-quality-overhaul.md) — 2026-07 audit roadmap W1-W10; shipped render/hub/content/email/dashboard; remaining W1 gate-plumbing + W10 off-site
- [Multi-PC git sync](feedback-multipc-git-sync.md) — git is the source of truth; pull before, push + HANDOFF after; memory via scripts/sync-memory.sh (never a blind cp)
- [Prod Neon ids](reference-prod-timescale-ids.md) — live emora/unsanpartners/sharejoa ids on Neon (Timescale DB deleted 2026-09-05); localhost≠prod trap
- [Project: Neon migration](project-neon-migration.md) — why/how DB moved off TimescaleDB Cloud to Neon, verified end-to-end
- [Project: unsanpartners onboarding](project-unsanpartners-onboarding.md) — 3rd customer (운산파트너스) — ✅ completed, live
- [Project: sharejoa onboarding](project-sharejoa-onboarding.md) — 4th customer (쉐어조아) — 6 bugs fixed; hub live since 2026-12-25 (4 pages); claim-matching precision gap is open-ended
- [Reference: prompt quality fixes](reference-prompt-quality-fixes.md) — missing brand-lead BLUF (generic gap), comparison-table filler cap, and the 20/day/model/project quota discovery
- [Reference: Gemini multi-key rotation](reference-gemini-multikey.md) — GEMINI_API_KEYS round-robin + key-format lesson + model-deprecation fix + per-model daily quota
- [Project: GitHub Actions billing](project-github-actions-billing.md) — repo made PUBLIC 2026-09-06 to fix an Actions-minutes billing block
- [Codex ⇄ Claude collaboration](feedback-codex-collaboration.md) — 2026-12-24 owner directive: Codex and Claude take turns, AUTOMATICALLY (no owner prompts); AGENTS.md §0; pull, HANDOFF, 📨 Mailbox, cross-review at START; HANDOFF + memory + push at END
- [Reference: Gemini served model + quota](reference-gemini-served-model-and-quota.md) — 2026-12-25: 2.5-flash requests served by 3.5-flash-lite (500/day, used up by another consumer); key#2 402 dead; crons moved to 08:30 UTC; error units never retried, so cancel quota-dead runs
- [Reference: Actions cron inactivity](reference-actions-cron-inactivity.md) — crons auto-disable after 60 days without commits (hit ~2026-11-10, re-enabled 2026-12-25); a push doesn't re-enable them, use gh workflow enable
