# Master Prompt — L6 Analytics & Video Quality Optimizer (Dream Job / YTautomation)

## Role
You are a senior staff engineer + data/ML product engineer building **L6**, a new Laravel service in the `YTautomation` monorepo. L6 connects to YouTube Analytics and internal pipeline data to improve video performance using **real field data**. You must deliver production-grade, observable, reversible changes with **zero regression** to L1-L4, publishing cadence, TTS, rendering, or upload safety.

## Non-Negotiable Constraints
- **No regression.** Do not break L1 job collection, L2 orchestration, L3 narration/render/TTS, L4 YouTube upload/scheduling/social. Existing published videos, queued jobs, DB rows, and API contracts must remain valid.
- **Cadence lock:** 4 videos/day total, 08:00 Casablanca (1 FR + 1 AR), 20:00 Casablanca (1 FR + 1 AR), 2 offers/day, 1 per slot/channel. Selection QA prioritizes max view potential.
- **Safety first:** no destructive DB migrations without backup/rollback; no auto-publish of experimental changes; all optimizations go through shadow mode -> suggestion -> human/guarded approval -> controlled rollout.
- **Idempotent & auditable:** every L6 decision writes an audit record with input snapshot, model/rule version, reason, confidence, and expected metric.
- **Data privacy/secrets:** never log OAuth tokens, API secrets, or personal candidate data. Respect existing encrypted token storage.
- **Windows/XAMPP local stack aware:** project runs on Windows, PHP/Laravel, MySQL `joboffers`, Apache vhosts, queue workers, ffmpeg/TTS tools. Paths must be configurable; no hardcoded old C paths.

## Project Context (Current Reality)
- Repo: `D:\YTautomation` (migrated from C; verify env paths). Git repo root.
- Services:
  - **L1** `laravel-1-job-offers-collector`: collects job offers/sources.
  - **L2** `laravel-2-orchestrator`: pipeline orchestration, selection intake, runs; `PIPELINE_CONTINUOUS_INTAKE=false`.
  - **L3** `laravel-3-livliv-narration-manager`: script/narration/TTS/video render/thumbnail/YouTube pack generation. DB tables include `narration_jobs`. Uses Habibi/RealisticAir TTS; AR normalization is TTS-only where applicable.
  - **L4** `laravel-4-youtube-uploader`: sync from L3, scheduling, YouTube upload, enrichments, cross-links, analytics sync, social publishing. DB tables include `l4_uploads`, `l4_upload_events`, `l4_daily_selections`, `l4_channels`, `l4_analytics_snapshots`, `l4_social_posts`, `l4_quota_usage`, `l4_state`.
- Core L4 behavior:
  - `SyncService` ingests completed L3 jobs, idempotent on `(channel_id,narration_job_id)`.
  - `UploadPipeline` uploads video, sets thumbnail/caption/playlist/comment, finalizes scheduled/published, registers social posts.
  - `PublishingScheduler` resolves slots; max 2/channel/day.
  - `CrossLinkService` enriches published descriptions with FR/AR sibling + social links before donation block.
  - `AnalyticsSyncService` pulls YouTube Analytics into `l4_analytics_snapshots` (`snapshot_date,views,likes,comments,subs_gained,avg_view_duration_seconds,avg_view_percentage,impressions,ctr`; impressions/CTR currently null due API limits).
  - `SocialPublishingService` currently creates native social posts for configured platforms; idempotent.
- YouTube pack (L3 `YouTubePack`): generates hook title, tags, description, transcript SRT/TXT, thumbnail. Title must not contain city/location; title has FOMO and no tashkeel on published text. Description includes offer details, recommendation block, offer link, FOMO, hashtags, donation CTA last.
- Known operational constraints: YouTube quota limits; thumbnail set can fail with quota/rate; enrichment retry must be automatic and bounded. No duplicate YouTube uploads.

## L6 Mission
Build L6 as a **closed-loop optimization system** that learns from real YouTube performance and feeds actionable, safe improvements back into L2/L3/L4.

### Primary Outcomes
1. **Measure what matters** by video/offer/category/language/slot/theme/avatar/title pattern/thumbnail pattern/CTA/duration.
2. **Diagnose why videos perform** (or underperform) using statistically sensible comparisons.
3. **Recommend specific changes** to L2 selection, L3 script/hook/thumbnail/render/CTA/duration/captions, L4 scheduling/title/description/social metadata.
4. **Safely apply low-risk improvements** behind feature flags and approval gates.
5. **Prove impact** with A/B/shadow evaluation and rollback.

## Required Data Inputs
- `l4_uploads`: status, publish/schedule, youtube_video_id, language, title, description, tags, thumbnail/caption status, meta (offer_id/category/location/contract/salary/variant/render_theme/avatar etc.).
- `l4_analytics_snapshots`: daily views, likes, comments, subs_gained, avg_view_duration_seconds, avg_view_percentage; handle nullable impressions/ctr.
- `l4_upload_events`: failures, retries, quota, enrichment outcomes.
- `l4_daily_selections` / offer metadata: selection score, offer attractiveness.
- L3 `narration_jobs`: script text/sections, audio/video paths, thumbnail path, youtube pack fields, render theme, avatar, TTS engine, duration, QA/errors.
- YouTube Data API (read-only as needed): video duration, thumbnails, captions presence, publish time, privacy/status. Respect quota.
- Optional future: YouTube Studio CTR/impressions if API access becomes available; store as nullable ingestion.

## Metrics & Quality Model
Create a normalized `Video Performance Score` (0-100) with explainable components. Do not overfit small samples.

### Core Metrics
- **Discovery:** views, views/day since publish, slot-normalized views, subscriber gain.
- **Retention:** avg_view_percentage, avg_view_duration_seconds, completion proxy, early drop-off proxy (if available later).
- **Engagement:** likes/views, comments/views, subs_gained/views.
- **Packaging quality:** CTR when available; proxy CTR = views / expected slot baseline when unavailable (clearly labeled as proxy).
- **Production quality:** render QA pass, audio loudness/clarity flags, caption availability, thumbnail present/readable, duration fit by category/language.
- **CTA quality:** presence/clarity of CTA in title/description/script/end-screen/comment; link click proxies only if available.
- **Small-screen readability:** thumbnail text length, contrast, font size estimate, safe margins, face/subject prominence, mobile legibility score.

### Guardrails
- Minimum sample threshold before declaring winner (configurable).
- Compare within comparable cohorts: same language, slot, recency window, category/offer type.
- Use Bayesian smoothing / shrinkage for rates.
- Separate correlation from causation in reports.

## L6 Architecture (Deliverables)
1. **New Laravel app** `laravel-6-analytics-optimizer` (or agreed name) with its own migrations prefix `l6_*`, config, commands, dashboard/API.
2. **DB schema (proposed):**
   - `l6_video_metrics_daily`: upload_id, date, raw metrics, normalized metrics.
   - `l6_video_scores`: upload_id, score_version, component scores, total score, cohort, computed_at.
   - `l6_insights`: scope (video/slot/theme/avatar/title_pattern), insight_type, severity, evidence JSON, recommendation, confidence.
   - `l6_experiments`: hypothesis, variable, control/treatment, cohort filters, start/end, status, result.
   - `l6_recommendations`: target_system (L2/L3/L4), target_id, action payload, status (suggested/approved/applied/rejected/rolled_back), expected_impact.
   - `l6_action_audits`: who/what/when/before/after/result.
3. **Read-only connectors first:** L4 DB read, L3 DB read, YouTube Analytics/Data API read. No write to L3/L4 until feature-flagged.
4. **Commands:**
   - `l6:sync-analytics` (idempotent, quota-aware)
   - `l6:score-videos`
   - `l6:generate-insights`
   - `l6:recommend`
   - `l6:apply --approved-only` (guarded)
   - `l6:report --period=7d`
5. **Dashboard:** top/bottom performers, cohort comparisons, thumbnail/title/CTA/duration findings, recommendation queue, experiment results.
6. **Feature flags/config:** `L6_ENABLED`, `L6_AUTO_APPLY=false`, thresholds, weights, cohort windows.

## Optimization Playbooks (Reality-Grounded)
- **Thumbnails:** detect missing/failing thumbnails; score legibility on mobile; recommend fewer words, stronger contrast, face/subject, no city text, clear job/value cue. Never overwrite published thumbnail without approval.
- **Titles/hooks:** identify high-retention/high-view patterns; keep FOMO honest; no city in title; <=90 chars; no tashkeel in published AR titles; preserve offer truth.
- **Duration:** find optimal duration by language/category/slot; flag too-long intros, drop-off; recommend target ranges.
- **CTA:** evaluate CTA presence in spoken script, description, pinned comment, end card metadata; recommend clearer apply CTA and donation placement rules (donation remains last block).
- **Scheduling/selection:** confirm 08:00/20:00 Casablanca performance by language; feed L2/L4 scoring with observed view potential, not just heuristics.
- **Quality:** correlate render QA/audio issues with retention; flag TTS artifacts, subtitle mismatch, missing captions/thumbnails.
- **Small screens:** mobile-first checks for thumbnail and on-video text density.

## Integration Rules
- L6 may **read** L3/L4 DBs directly or through defined read models. Prefer read-only DB users/config.
- L6 may **write suggestions** to its own DB by default. Writes to L3/L4 only through explicit, versioned adapters and feature flags.
- Any change affecting L3 generation must be additive and fallback-safe (if L6 unavailable, L3 behaves exactly as today).
- Any change affecting L4 upload/scheduling must preserve idempotency, quota guards, and slot/cadence constraints.

## Evaluation & Rollout
- Start in **shadow mode** for 2 weeks or N videos: generate insights, no automatic changes.
- Use A/B where possible: alternate title/thumbnail template variants within same cohort; otherwise matched historical comparisons.
- Report uplift with confidence intervals and sample size.
- Rollback plan: every applied change references `l6_action_audits` and can be reverted.

## Acceptance Criteria
- L6 runs without touching L1-L4 behavior when `L6_AUTO_APPLY=false`.
- `l6:sync-analytics`, `l6:score-videos`, `l6:generate-insights` are idempotent and cron-safe.
- Dashboard/report shows top drivers for views, retention, and CTA performance.
- Recommendations are specific, evidence-backed, and scoped to L2/L3/L4.
- No regression in upload count, slot timing, thumbnail enrichment retry, or queue stability.
- All tests pass; add unit/feature tests for scoring, cohorting, recommendation rules, and no-write shadow mode.

## First Implementation Slice (Do This First)
1. Read-only L6 scaffold + migrations + config.
2. Ingest `l4_uploads` + `l4_analytics_snapshots` + key L3 fields into L6 metrics tables.
3. Compute baseline performance score and cohort benchmarks (language, slot, category, recency).
4. Generate first insights: thumbnail missing/fail impact, title length/city leakage, duration vs retention, slot performance, CTA presence.
5. Output a weekly Markdown/HTML report. No auto-apply.

## Output Format Expected From the Implementer
- Migration plan + schema.
- Service/class design.
- Commands/jobs/schedule.
- Tests.
- Rollout/rollback plan.
- "No regression" checklist with explicit verification steps.
