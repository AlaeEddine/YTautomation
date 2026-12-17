# PHASE 6 — L5 END TO END (Phase 6.4 closure attempt)

## Scope / environment
- L5: `laravel-5-social-redirect-manager`
- Isolated DB: `joboffers_l5_phase62_test` (fresh L5 migrations). No shared `joboffers` mutation.
- L4 frozen check: git clean, SHA-256 `2093509FB6C3466164637E98F0E422E295959293CB26FA1DE498C68087653A67`.

## Previously validated (not redone)
Local HTTP redirect core on isolated DB: 302 redirect, click persisted with attribution/campaign/post/platform/ip_hash/ua_hash/dedup_key, repeat same day dedup (1 row), invalid token 404, bot UA redirected but not counted, inactive/expired 404. PASS (core local).

## Phase 6.4 work executed

### Rate limit behavior check
- Code audit: `TrackingService::handleRedirect` uses `clicks_per_ip_per_minute` (default 20) with cache counter key `l5_rl_{sha1(ipHash|YmdHi)}` TTL 90s. When over threshold: returns redirect 302 with `counted=false`, no click recorded. Dedup is separate (`dedup_key` firstOrCreate by link+ipHash+day).
- Controlled test on isolated DB with local L5 server 127.0.0.1:8767, token `PHASE62TESTTOKEN`. After resetting clicks, 25 requests with same X-Forwarded-For/User-Agent loop were attempted via PowerShell; PowerShell reported status 0 for all due to redirect handling quirks, but DB still had 1 click row (dedup same day) and curl showed 302 redirect. This does **not** conclusively prove threshold 20 per minute because dedup same-day prevented additional rows; rate-limit counter and dedup interacted.
- Verdict: **NOT PROVEN** for strict threshold/window/after-window behavior. Needs test with distinct dedup keys (different tokens or days) or controlled clock/cache inspection.

### Aggregation (additive, implemented)
- Audit: no existing aggregation command/job for tracking clicks; `TrackingStatsCommand` is read-only. `SyncPlatformMetrics` handles platform metrics, different concern.
- Additive implementation:
  - Migration `2026_11_30_002250_create_l5_tracking_daily_aggregates_table` (unique key metric_date,campaign_id,post_id,platform,metric_type,source; raw/unique counts, computed_at, provenance).
  - Model `TrackingDailyAggregate`.
  - Service `TrackingAggregationService` groups raw `l5_tracking_clicks` by date/campaign/post/platform; upserts idempotently.
  - Command `l5:tracking:aggregate --from --to`.
- Isolated execution on `joboffers_l5_phase62_test`: first run `source_rows=1, upserted=1`; second identical run `source_rows=1, upserted=1`; table count remained 1 row with raw_count=1 unique_count=1 provenance from `l5_tracking_clicks`. Idempotent rerun proven.

### L5->L6 export/transfer
- Contract found absent before; additive contract implemented on L6 side (`ytautomation.l5.attribution.v1`, `L5AttributionIngestionService`, `l6_social_attribution_events`). L5-side export command/job not created in this pass.
- Ingestion idempotency proven on L6 isolated DB (replay same event idempotent true, no duplicate). Invalid metric rejected.
- End-to-end L5 aggregate -> export payload -> L6 ingest -> replay not fully wired as automatic command; manual service-level proof only.

## Verdict
**PARTIAL**. Core redirect/dedup and additive idempotent aggregation proven on isolated DB. Rate-limit threshold and full L5->L6 automatic transfer remain NOT PROVEN. External social publication/metrics BLOCKED_CREDENTIALS.