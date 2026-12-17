# PHASE 6 — AUTONOMOUS L6 ENGINE (Phase 6.4 closure attempt)

## Scope / environment
- Workspace: `D:\YTautomation`
- L6: `laravel-6-analytics-intelligence`
- Isolated DB only for tests: `joboffers_l6_phase62_test` (MySQL 127.0.0.1, user root). No shared `joboffers` mutation.
- L4 frozen check: `git -C laravel-4-youtube-uploader status --short` empty; ZIP SHA-256 `2093509FB6C3466164637E98F0E422E295959293CB26FA1DE498C68087653A67`.

## Already validated (not redone)
- RecoveryProofJob controlled interruption/resume: job id 18, uuid `e69eca4b-fa8a-4b2b-8392-e764b7437c7e`, attempts 2, `business_effect_count=1`, jobs/failed empty after resume. PASS (controlled fixture only).

## Phase 6.4 work executed

### 1) Apply/Evaluate guard completion (isolated DB)
Migrations applied on `joboffers_l6_phase62_test`:
- `2026_11_30_002031_add_expiry_revocation_to_l6_recommendations_table` (additive: `expires_at`, `revoked_at`, `revocation_reason`; compatible with L2 semantics).

Code changes (additive/guarded):
- `app/Models/Recommendation.php`: casts + `isExpired/isRevoked` helpers.
- `app/Services/Learning/RecommendationService.php`: `apply()` now returns blocked reasons for `revoked`, `expired`, `not_approved`, `shadow_period`, `insufficient_data`; keeps idempotent `already_applied`; `autoApplyApproved()` excludes expired/revoked and reports blocked reasons; `payloadFor()` includes `expires_at/revoked_at/revocation_reason`.

Matrix test (`_tmp_l6_apply_matrix.php`, isolated DB, `L6_ENABLED=true`, `L6_AUTO_APPLY=true`, shadow 14 days):
- draft apply: `not_approved` (id 12)
- rejected apply: `not_approved` (id 13)
- expired apply: `expired` (id 14)
- revoked apply: `revoked` (id 15)
- already applied: `already_applied` (id 16)
- insufficient data: `insufficient_data` sample 2/conf 0.2 (id 17)
- shadow period: `shadow_period` approved 2026-11-29 (id 18)
- autoApply: eligible 2, applied 1 (id 11), blocked insufficient; approved repeat idempotent `already_applied` same audit id 2.
- Counts: recs 8, audits 1, applied 2. No double-apply.

Positive apply+evaluate (`_tmp_l6_eval_ok.php`, isolated DB, `L6_AUTO_APPLY=false` config simulation in-script): applied recommendation evaluated with sufficient cohorts gave `confirmed`, baseline mean 40, variant mean 55, evaluation row persisted (1).

Config restored: `L6_AUTO_APPLY=false` present in `laravel-6-analytics-intelligence/.env`.

### 2) L5->L6 ingestion contract (additive)
- New L6 migration: `2026_11_30_002250_create_l6_social_attribution_events_table` (dedupe_key unique, contract/version/source/platform/campaign/content/metric/date/value/provenance/payload). Additive; no YouTube Analytics merge.
- New model `App\Models\SocialAttributionEvent`.
- New service `App\Services\Ingestion\L5AttributionIngestionService` contract `ytautomation.l5.attribution.v1`, allowed metrics `l5.redirect.clicks.raw|unique`, rejects youtube.* metrics, idempotent by dedupe hash.
- Isolated test (`_tmp_l6_ingest_test.php`, `joboffers_l6_phase62_test`): first ingest ok/idempotent false; replay ok/idempotent true same dedupe/id; invalid youtube metric rejected; count 1.

## Not proven / limits
- Full positive auto-apply with temporary .env toggle was not performed as a long-running process; logic proven in isolated config script and .env restored. Production-like scheduler/worker apply path in clean window: NOT PROVEN.
- Evaluation idempotency on repeated evaluate call and insufficient-data evaluation path need dedicated test; current evidence shows one persisted evaluation.
- Windows persistent supervision/service: PARTIAL/NOT PROVEN (no NSSM/service installed; preexisting php processes untouched).
- Global real-data loop: NOT VALIDATED.

## Verdict
**PARTIAL**. Core guards and additive contracts implemented/tested in isolated DB; full autonomous production proof and persistent supervision remain unproven.