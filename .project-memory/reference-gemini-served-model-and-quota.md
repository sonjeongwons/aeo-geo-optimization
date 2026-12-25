---
name: reference-gemini-served-model-and-quota
description: "2026-12-25 — Google serves our gemini-2.5-flash requests with gemini-3.5-flash-lite (500/day bucket, exhausted by another consumer); error work units are never retried, so cancel quota-dead runs"
metadata:
  node_type: memory
  type: reference
  originSessionId: 301efca5-76fe-41dd-b141-0c1710a43f4d
  modified: 2026-12-25T03:51:20.945Z
---

Found during a manual `measure.yml` run on 2026-12-25 (run `51718023380`):

- **Served model ≠ requested model.** `response_raw.provider_meta->>'modelVersion'`
  shows that `gemini-2.5-flash` requests were answered by `gemini-2.5-flash` up to
  2026-11-09, but by **`gemini-3.5-flash-lite`** on 2026-12-25. Google silently
  re-routes the old id. This matters for §7: a report that labels the measurement
  "gemini-2.5-flash" is measuring a different engine. The report should use the
  served `modelVersion`.
- **The quota bucket follows the served model.** The 429 said
  `generate_content_free_tier_requests, limit: 500, model: gemini-3.5-flash-lite`,
  "per day". The 2026-09 note about "20/day for gemini-2.5-flash"
  ([[reference-prompt-quality-fixes]]) no longer describes the binding limit.
- **Someone else is using up the quota.** This repo had made only about 11 calls that
  day before both keys' projects returned 429. So another app is very likely sharing
  the Google project(s); the owner's other apps are suspected but not verified.
  Fix: give this repo's keys their own projects ([[reference-gemini-multikey]]).
- **Reset at 00:00 Pacific:** 08:00 UTC in winter, 07:00 UTC in summer. The 429 says
  "Please retry in Xh". The cron times (Mon 03:00 UTC measure, Tue 04:00 UTC publish)
  fall 19–20 hours into the quota day, which is the worst possible time.
- **Error work units are permanent.** A resumed baseline runs only `pending` units
  (`repo.findPendingWorkUnitKeys`). A run whose quota is gone turns one pending unit
  into an error about every 2 minutes. **Cancel it** (`gh run cancel`) to keep the
  units; it resumes 2 hours or more later. On 2026-12-25 cancelling kept
  unsanpartners 16, sharejoa 8 and emora 15 units pending.
- How to diagnose quickly, read-only on prod: group `response_raw` by day, `model_id`,
  `modelVersion` and status; read `provider_meta->>'message'` on the error rows
  (redact `AIza…` keys).
