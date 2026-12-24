

## Session 134 — A-to-B recorder phase mapping correction (2026-12-24)

The four cognitive/game steps do not require four persisted recorder phases. Existing schema-v3 design uses `unprompted_exploration -> forecast_trial -> holdout_transfer`; the participant's model commitment should be an immutable typed event within `unprompted_exploration`, and the transition to `forecast_trial` must be gated on it. This corrects the persisted-state interpretation in Session 133's v1 contract while preserving the decision history. See [A-to-B recorder phase mapping v1.1](experiments/exp-001/a-to-b-recorder-phase-mapping-v1-1.md) and [Session 134 devlog](devlog/2026-12-24-session-134.md).

Run #316 was re-inspected: exact tested SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`, Godot 4.4.1, all 8 summarized steps successful, decoded log 65,297 chars, **487 passed / 0 failed**. Current main HEAD `cde3646b8d59fbbde13de1a59282839e0350ad45` and this documentation update are not covered by that run. Repository-wide latest-run enumeration is not exposed by the connected GitHub action surface in this session.


## Session 135 — Schema-v4 implementation gate

Source inspection confirms schema v3 cannot accept or replay a `model_committed` event because its event allowlist is closed. The A-to-B pilot therefore requires an explicit schema-v4 protocol profile, typed immutable commitment event, replay checks and transition gate, while preserving v1-v3 compatibility. Run #316 was re-inspected: Godot 4.4.1, 8/8 steps successful, decoded log 65,297 chars, 487 passed / 0 failed for SHA `b8042ae`; this does not verify current HEAD `3055eb2`. No runtime changes or tests were made in Session 135.


## Session 136 — Schema-v4 contract refinement (2026-12-25)

The v4 design now explicitly separates schema version from experiment protocol profile. V4 must persist a required profile in session_started; the v3 allowlist remains closed and unchanged. A-to-B-only commitment validation and transition gating must not change generic sessions. Replay must enforce one immutable commitment, while the coordinator separately blocks B mutation/strike until the visible-target forecast is complete. Run #316 verifies exact code SHA b8042ae162ec4a2faf32698c42a8c5e34c43a7db: 8/8 summarized steps, decoded 65,297-character log, 487 passed / 0 failed. Current docs HEAD 4a7f038 is not covered. No runtime/tests changed. See [Session 136](devlog/2026-12-25-session-136.md) and [technical design](experiments/exp-001/technical-design.md).


## Session 137 — Schema-v4 migration replay trap (2026-12-25)

### Question and hypothesis
Can schema v4 be introduced by changing SCHEMA_VERSION and adding protocol_profile/model_committed while retaining the current replay path? Hypothesis: no; legacy migration must normalize version-specific payloads before replay through the v4 validator.

### Verified source facts
- Current main at start: 645f955f6c76980d8f7954ffa6ce10c7d7efa052 (confirmed by repository-scoped commit search ordered by committer date).
- In `session_event_recorder.gd`, SCHEMA_VERSION is 3; EVENT_PAYLOAD_KEYS is closed; `session_started` requires only build, initial_world_revision and topology_fingerprint.
- `load_json` accepts serialized versions 1, 2 and 3, then creates a candidate recorder and replays each normalized event through `candidate.append_event`. Appended events receive the candidate's current SCHEMA_VERSION.
- `session_recording_session.gd` has `start(recording_consent, session_id, phase, start_payload)`; it creates the recorder only after explicit consent and currently has no protocol-profile argument.
- `project.godot` does not pin an engine version or identify a desktop/Web deployment target.

### Newly identified migration trap
When SCHEMA_VERSION becomes 4 and v4 `session_started` requires `protocol_profile`, unchanged replay of v1-v3 events through the v4 append validator will reject legacy `session_started` payloads. A safe migration adapter must normalize legacy start payloads to an explicit generic profile before candidate replay. It must not fabricate `model_committed`, hidden evaluator data, or participant statements. Preserve the original serialized version for validation decisions until each legacy event has passed its version-specific normalization; then emit normalized in-memory events as v4. This is a migration rule, not permission to loosen the v3 allowlist.

A second compatibility requirement: v1/v2 forecast payload normalization already occurs before append. Keep that transformation version-scoped and test it alongside the new generic-profile normalization. Migration must be atomic: on any invalid event, the target recorder remains empty and unchanged.

### Decision and alternatives
- Selected: explicit migration adapter (v1/v2 forecast conversion plus legacy generic-profile injection) followed by strict v4 candidate replay.
- Rejected: adding an optional protocol_profile to v3; this changes a closed schema contract.
- Rejected: fabricating a commitment for legacy traces; it would falsely attribute an unrecorded cognitive act to a participant.
- Rejected: replaying all legacy payloads with permissive v4 validation; it would erase version-specific guarantees.

### CI and source verification
- Current main HEAD at start: 645f955f6c76980d8f7954ffa6ce10c7d7efa052. Push-triggered workflow lookup for this exact SHA returned no runs.
- Rechecked Run #316 (ID 51564966518), job 159369159382. All eight job steps completed successfully: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Re-fetched decoded job log: 65,297 characters; final line reports `TEST SUMMARY: 487 passed, 0 failed`. Explicit tail assertions include producer rejection of object_06/07/08, rejection of unrecognized observation content, no append on rejected inputs, cancellation distinction, and refusal to capture without consent. The cleanup log includes an actions/checkout@v4 Node.js 20 deprecation warning; it did not change job conclusion.
- Run #316 tests exact code SHA b8042ae162ec4a2faf32698c42a8c5e34c43a7db, not current main HEAD 645f955. No current-HEAD CI or local Godot test is claimed.
- Attempts to locate test/workflow files using likely paths returned 404; repository code-search queries returned no matches. No source/runtime/test files were changed because the exact test runner path and executable local engine were not established in this run. This is recorded as a deliberate no-code-progress result, not a successful implementation.

### Current public engine facts
Godot 4.8 stable was released 2026-12-10; 4.9-dev1 is dated 2026-12-23 and is development-only. The official release policy recommends the newest stable version for new projects and testing regressions when moving minor versions. Keep CI on 4.4.1 until a separately controlled 4.8 compatibility run is possible; do not move to 4.9-dev1. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.

### Feedback scan
Open and closed issue searches each returned zero; open and closed PR searches each returned zero. Consequently no issue conversation comments, PR conversation comments, review submissions, or inline review threads had targets; no new external IDs/authors/timestamps/URLs were observed. Repository metadata does not expose `has_discussions`; Discussions availability and comments remain unverified. No replies or reactions were made.

### Limitations and unresolved questions
- The actual test runner path and CI workflow path were not found through the current search surface; guessed paths returned 404.
- No v4 code, local test, current-HEAD CI, A-to-B Coordinator test, or human pilot was completed.
- Need decide exact generic profile identifier and whether participant model text should be free-form or bounded structured fields before implementation.
- Need test that failed migration leaves the target recorder entirely unchanged, including phase, event array, elapsed clock and all derived indexes.
- Need verify current branch head again before writes; commit-scoped workflow lookup is not repository-wide latest-run enumeration.

### Next step
Locate the actual test runner and CI workflow through repository tree/code search or commit diffs. Implement the migration adapter and v4 profile/event contract in isolation; add fixtures for v1, v2 and v3 imports, v4 round-trip, generic-profile behavior, missing/duplicate/late commitment, bounded payload validation, and atomic failure. Then run local Godot if available and verify the exact pushed SHA through Actions job steps and decoded logs. No paid AI API, external cost, public post/issue/PR/Discussion, reply or reaction was used.
