# PHASE 6 — TEST RESULTS (Phase 6.4 closure attempt)

## Guardrails
- L4 git status: clean before/after.
- L4 ZIP SHA-256: `2093509FB6C3466164637E98F0E422E295959293CB26FA1DE498C68087653A67` (verified start and end).
- Shared DB `joboffers`: NO mutation/restore/reset/migrate-fresh/rollback.
- Isolated DBs used: `joboffers_l6_phase62_test`, `joboffers_l5_phase62_test`.

## Executed commands/tests (representative)

### L6
- `php artisan migrate --force --path=database/migrations/l6` on `joboffers_l6_phase62_test` — PASS (includes expiry/revocation and social attribution migrations).
- `php -l` on changed L6 files — PASS.
- `_tmp_l6_apply_matrix.php` (isolated DB, features enabled, auto_apply true in-script): draft/rejected not_approved, expired/revoked/insufficient/shadow blocked with reasons, approved auto-applied once, repeat already_applied same audit; counts recs=8 audits=1 applied=2 — PASS.
- `_tmp_l6_eval_ok.php` (isolated DB): applied recommendation evaluated with sufficient cohorts -> `confirmed`, baseline 40, variant 55, evaluation row persisted — PASS.
- `_tmp_l6_ingest_test.php` (isolated DB): L5 attribution contract ingest first ok, replay idempotent same dedupe/id, youtube metric rejected, count 1 — PASS.
- L6 config restored: `L6_AUTO_APPLY=false`.

### L5
- `php artisan migrate --force --path=database/migrations/l5` on `joboffers_l5_phase62_test` — PASS (includes tracking daily aggregates migration).
- `php -l` on changed L5 files — PASS.
- `php artisan l5:tracking:aggregate --from=2026-11-01 --to=2026-12-01` twice — PASS; same 1 row upserted, no duplicate rows.
- Rate-limit HTTP probe — NOT PROVEN (dedup/PowerShell redirect handling confounded threshold measurement).

### Not executed / incomplete
- L2 isolated scheduler->queue->worker auto-pull proof — NOT PROVEN.
- Full L5->L6 automatic export command/job wiring — NOT PROVEN.
- L6/L5 targeted PHPUnit suites, migration rollback/rebuild on isolated DBs — NOT EXECUTED in this pass.
- Rate-limit strict threshold/window/after-window with distinct dedup — NOT PROVEN.

## Verdict summary
- L6 apply/evaluate guards: **PASS (isolated fixtures)**.
- L6 recovery fixture: **PASS (controlled)**.
- L5 aggregation idempotency: **PASS (isolated)**.
- L5 rate limit: **NOT PROVEN**.
- L5->L6 transfer: **PARTIAL** (L6 ingestion contract/idempotency proven; L5 export+auto wiring not proven).
- L6->L2 automatic integration: **PARTIAL/NOT PROVEN**.