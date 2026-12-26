

## Session 134 — Recorder phase mapping correction (2026-12-24)

The Session 133 A-to-B contract's four cognitive/game steps must not be mistaken for four recorder phases. Existing schema-v3 phase-transition design specifies `unprompted_exploration -> forecast_trial -> holdout_transfer`. Map `discovery_a` to `unprompted_exploration`; represent `model_commitment` as a single immutable typed event within that phase; map `forecast_b` to `forecast_trial`; map `transfer_b` to `holdout_transfer`. The transition to `forecast_trial` is invalid until the commitment event validates. If the v3 event allowlist/replay contract cannot safely represent it, introduce schema v4 rather than adding a fourth phase. See [A-to-B recorder phase mapping v1.1](a-to-b-recorder-phase-mapping-v1-1.md).

The exact event allowlist/replay source still requires inspection before implementation. No runtime or tests changed in Session 134. Run #316 verifies only SHA `b8042ae...` with 487 passed / 0 failed, not current main HEAD. No human or novelty result is claimed.


## Session 135 — Verified schema-v4 requirement

The actual schema-v3 source has a closed event allowlist and no `model_committed` type. The loader replays through the same allowlist. Thus the integrated A-to-B protocol cannot safely append or reload a commitment event under v3. Schema v4 is required unless the research protocol is redesigned to use a different existing typed representation. Selected design: explicit protocol profile, one immutable commitment event in `unprompted_exploration`, exact replay validation, transition gate, and unchanged v1-v3 compatibility. No runtime changes or tests were made. Run #316 verifies only SHA `b8042ae`: 487 passed / 0 failed; current HEAD is not covered.


## Session 136 — Schema-v4 contract refinement (2026-12-25)

The schema-v4 decision is retained, but source-level inspection of the actual recorder exposed additional migration details that must be specified before implementation.

- SCHEMA_VERSION is currently a single constant used both by the serialized envelope and every appended event. load_json accepts only versions 1, 2 and 3, then replays through append_event; the candidate recorder therefore normalizes loaded events to its current schema.
- The v3 event allowlist is closed. session_started currently permits only build, initial_world_revision and topology_fingerprint; there is no persisted protocol profile. A profile cannot be added as an unversioned optional v3 field without weakening the version contract.
- SessionRecordingSession.start() constructs the recorder and appends session_started; it currently has no profile argument. The profile must be passed at session creation and recorded in the v4 start event.
- The recorder validates event chronology and forecast references, but cannot alone prevent world mutation in the room. The A-to-B coordinator must gate B interaction/strike as well as phase transition until the participant forecast is committed.

### Refined v4 contract
1. V4 envelope and events consistently identify schema version 4. V1-v3 inputs remain accepted by their existing version-specific rules; replay normalizes them in memory and a subsequent serialization emits v4. Never synthesize model_committed for legacy traces.
2. Add a required v4 protocol_profile in session_started, with an explicit generic profile for ordinary sessions and a named A-to-B pilot profile. The v3 allowlist remains unchanged.
3. model_committed is valid only for the A-to-B profile and only once, while the active phase is unprompted_exploration. Require bounded, normalized causal_claim, alternative_hypothesis and counterfactual_prediction strings; reject unknown keys and invalid/empty values atomically.
4. A-to-B transition to forecast_trial requires the commitment. Generic v4 sessions preserve the prior transition behavior. Replay rebuilds the commitment index and enforces the same rule, rather than trusting the serialized final phase.
5. The coordinator separately freezes the B target set before forecast entry, requires a complete forecast over exactly visible target IDs, and blocks B mutation/strike until forecast commit. These are gameplay invariants, not merely recorder schema checks.
6. Keep participant payloads free of evaluator labels, hidden topology, semantic role identifiers and scoring keys. Review whether bounded structured text is sufficient before retaining unrestricted free text.

### Alternatives and decision
- Reusing hypothesis_authored remains rejected: it cannot atomically capture the three distinct commitment dimensions or enforce one-shot semantics.
- Treating protocol profile as an unversioned v3 extension is rejected because v3's allowlist and replay contract are closed.
- Requiring commitment for every v4 session is rejected; it would silently change generic recorder behavior. Profile-scoped enforcement is selected.

### Verification and limits
- Re-inspected exact source prototypes/exp-001-godot/scripts/session_event_recorder.gd and session_recording_session.gd. No runtime or test files were changed.
- Re-inspected Run #316 (ID 51564966518), job 159369159382: all eight summarized steps succeeded; decoded log length 65,297 characters; final TEST SUMMARY: 487 passed, 0 failed. Exact tested code SHA: b8042ae162ec4a2faf32698c42a8c5e34c43a7db. This run does not cover current documentation HEAD 4a7f038 and is not claimed to be repository-wide latest; the connector exposes commit-scoped run lookup only.
- The final log contains expected malformed-JSON negative-fixture diagnostics and a Node.js 20 deprecation warning during cleanup; neither changed the successful job result.
- No schema-v4 code, local test, current-HEAD CI, A-to-B coordinator test or human pilot was completed. No claims about player discovery, causal understanding, transfer, novelty or enjoyment.

### Feedback scan
Open/closed issue searches and open/closed PR searches returned zero. No targets existed for issue comments, PR conversation comments, review submissions or inline review threads; no new author/ID/timestamp/URL was observed. The current repository metadata response does not expose has_discussions, so Discussion availability/comments could not be independently verified this run. No replies or reactions were made.

### Next step
Implement v4 recorder changes in isolation, starting with protocol profile serialization and version-aware replay. Add fixtures for v1-v3 loading and v4 round-trip; test generic-profile transition compatibility, A-to-B missing/duplicate/late commitment rejection, payload bounds and atomic failure. Only then add the coordinator's forecast-complete gate and room-level mutation/strike block. No paid AI APIs, external costs or public contributions were used.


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


## Session 138 — Implementation path recovery

The exact current source and test paths are now established: `prototypes/exp-001-godot/scripts/session_event_recorder.gd`, `prototypes/exp-001-godot/scripts/session_recording_session.gd`, and `prototypes/exp-001-godot/tests/test_runner.gd`. The runner's recorder integrity tests begin at line 1422; consent lifecycle tests begin at line 1651. The existing legacy test explicitly expects v1 export to normalize to schema 3, so v4 implementation must update that assertion and add explicit v3-import coverage rather than merely bumping the constant.

Run #316 was re-fetched: exact tested code SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`, Godot 4.4.1, all 8 summarized steps successful, decoded log 65,297 characters, final `487 passed / 0 failed`. It does not cover current HEAD `79352f3`. Current-HEAD push lookup returned no run; repository-wide latest-run enumeration and workflow YAML path remain unverified in this run.

No runtime or test files changed. The previous path-discovery blocker is resolved, but a blind v4 schema bump is rejected: stage recorder, lifecycle, migration and tests together. Preserve v1/v2 forecast normalization, add v3 as an explicit legacy version, normalize legacy start events to a generic profile, and never fabricate a commitment. Only A-to-B requires one immutable commitment before the forecast phase. Next: implement this vertical slice and verify the exact pushed SHA with decoded Actions logs. Human experience outcomes remain untested.


## Session 139 — Corrected live-recording audit (2026-12-25)

A fresh GitHub API audit supersedes the stale checkpoint that said HeldOutRoom did not integrate recording. Current main already contains a consent-gated live integration in `scripts/held_out_room.gd` and room-level tests in `tests/test_runner.gd`.

Verified behavior:
- The room starts without a recording session or producer. Before an explicit decision, gameplay input is gated; Y grants recording consent and N declines recording.
- A granted session creates the recorder and participant event producer only after the consent decision.
- Drag pickup time is captured; release records the controller's accepted/rejected/cancelled resolution. Strike records only the neutral participant ID and qualitative intensity emitted by the participant observation presentation DTO.
- The room test checks one attempt/resolution for rejected, accepted and cancelled drags, pickup-time timestamping, visible observation category, evaluator/raw-physics sentinel exclusion and JSON round-trip.
- Existing lifecycle and trace-store tests verify denied consent, no capture without consent, separate explicit export consent, portable export, and no evaluator-only fixture data in exported events.

Latest Actions enumeration (repository-wide API, first page, 10 runs; total_count 319): Run #319, ID 51652566344, push event, exact tested SHA 1e4a91c79ee29946ed5cb0266148b22f7c56c4e0, job 159661939573. All eight reported job steps succeeded. Decoded log length 65,369 characters; final line: `TEST SUMMARY: 487 passed, 0 failed`. The expected malformed-JSON negative-fixture diagnostics occur before their corresponding PASS assertions. URL: https://github.com/airanpaku-commits/main/actions/runs/51652566344. Current main HEAD is da812e4f1a36d6f098e3482a7819ed6a7557290b; Run #319 tests its parent code commit, not the documentation-only HEAD.

Correction to priority: minimal consent-gated HeldOutRoom recording is no longer future work; it is present and covered by Run #319. The next implementation priority is schema v4 profile-aware recording and v1-v3 migration. Current recorder is still schema v3. Do not duplicate the existing room integration.

Public comparison refresh: seeton/ai-world-rule-engine describes a Godot 4 data-driven rule-package simulation and AI-proposed rule workflow (https://github.com/seeton/ai-world-rule-engine; issues https://github.com/seeton/ai-world-rule-engine/issues/60 and /issues/85). This confirms that AI-assisted rule generation/editing is not a sufficient novelty claim. The potentially differentiating claim remains blind causal discovery and transfer to a held-out topology, which has not been evaluated with human participants.

Feedback/access: repository API reports issues=[] and pulls=[] (all-state REST lists); has_discussions=false. Thus no issue/PR conversation comments, reviews or inline review comments have targets; Discussions are disabled according to repository metadata. No replies or reactions were made.

No runtime code changed in this session. No local Godot run was performed. Human discovery, causal understanding, transfer, novelty and enjoyment remain untested.


## Session 140 — A-to-B v4 commitment contract frozen (2026-12-25)

### Research question and hypothesis
What is the smallest auditable persistence contract that captures a participant's causal model before showing held-out topology B, without changing generic recording semantics or inventing legacy participant intent?

Hypothesis: a schema-v4 protocol profile plus one immutable typed commitment event is sufficient. The four cognitive steps remain mapped onto the existing three persisted phases; the commitment is an event inside `unprompted_exploration`, not a fourth phase.

### Verified source facts
- Current main at session start: `da812e4f1a36d6f098e3482a7819ed6a7557290b` (verified by direct commit fetch and branch file contents).
- `session_event_recorder.gd` is schema v3. Its event payload allowlist is closed; `session_started` requires build, initial revision and topology fingerprint. `load_json` accepts versions 1, 2 and 3 and replays normalized payloads through a candidate recorder's strict append path.
- `SessionRecordingSession.start(recording_consent, session_id, phase, start_payload)` creates the recorder only after explicit consent; it currently has no protocol-profile parameter.
- The live HeldOutRoom integration is already present: Y/N recording decision, room-owned session/producer after consent, accepted/rejected/cancelled drag resolution capture, display-DTO observation capture and room-level trace checks. This supersedes older checkpoint statements that it was absent.
- Run #319 (ID 51652566344) is the first entry in the repository Actions list inspected for this session (the list reports total_count 319). It tests exact SHA `1e4a91c79ee29946ed5cb0266148b22f7c56c4e0`; job `test` ID `159661939573`. All eight summarized steps succeeded. Decoded log length: 65,369 characters. Final line: `TEST SUMMARY: 487 passed, 0 failed`. Godot 4.4.1. Two JSON parser ERROR diagnostics are emitted by malformed-input negative fixtures and followed by their PASS assertions; they are not an unexplained suite failure. The checkout action Node.js 20 deprecation warning appears during cleanup. Run URL: https://github.com/airanpaku-commits/main/actions/runs/51652566344.
- Current documentation HEAD `da812e4` is not the tested SHA; the run verifies its parent code tree. No local Godot execution occurred.

### Contract decision (design, not yet runtime implementation)
- Schema version: 4. Keep v1, v2 and v3 as explicit legacy inputs. Do not loosen or rewrite the v3 event allowlist.
- Protocol profile is required in the v4 `session_started` payload. Exact identifiers: `generic_v1` and `a_to_b_transfer_v1`.
- Add `model_committed`, legal only for `a_to_b_transfer_v1` and only while active phase is `unprompted_exploration`. It may occur exactly once. The phase transition to `forecast_trial` is rejected until this event exists. Duplicate or late commitments are rejected atomically.
- Required commitment fields: `causal_claim`, `alternative_hypothesis`, `counterfactual`. Each is a string, trimmed at both ends before persistence, non-empty after trimming, and limited to 1,000 characters after trimming. Do not store confidence, correctness labels, evaluator answer keys, hidden topology, semantic role names or model-generated interpretations as participant fields.
- Generic profile preserves current phase behavior and does not require a commitment. A-to-B profile enforcement must also be replay-enforced, not merely a UI check.
- Existing phases remain `unprompted_exploration -> forecast_trial -> holdout_transfer`. The commitment is attributed to `unprompted_exploration`. The coordinator separately prevents B mutation/strike until the visible-target forecast is complete; recorder phase gating alone cannot establish that UI condition.
- v1/v2 forecast normalization remains version-scoped. v1-v3 imports normalize the legacy start event to `generic_v1` before strict v4 candidate replay. Never synthesize `model_committed` for historical traces. Migration remains atomic: a failed import leaves the destination recorder, phase, indexes and elapsed clock unchanged.

### Alternatives and rationale
- Rejected a fourth persisted phase: it duplicates a cognitive distinction already expressible as an immutable event and would rewrite established phase chronology.
- Rejected optional profile in v3: it silently changes a closed schema contract.
- Rejected free-form unbounded participant text: it creates uncontrolled trace size and weak validation. The 1,000-character per-field cap is a conservative implementation bound, not a validated cognitive optimum.
- Rejected migration that fabricates a commitment: historical traces did not capture that act, so adding it would falsify participant evidence.

### Exact changes this session
- Re-inspected Run #319 job summary and decoded log, then fetched the recorder, lifecycle, room and test sources.
- Confirmed the live room integration and corrected the work priority: do not duplicate it.
- Froze the profile identifiers, commitment fields, bounds, phase placement, replay requirements and legacy migration rule in the experiment technical design and READMEs.
- No runtime or test source changed; no local Godot run was performed. No test count is attributed to this documentation-only session.

### Feedback scan and access
- All-state issue search: 0 open and 0 closed.
- All-state PR search: 0 results. Therefore there are no issue/PR conversation comments, review submissions or inline review threads with targets; no new external stable IDs, authors, timestamps or comment URLs were found since checkpoint. No replies or reactions.
- Repository metadata reports `has_discussions=false`; Discussions are disabled. No Discussion comments to inspect.

### Limitations and unresolved questions
- Run #319 does not cover current documentation HEAD and does not test schema v4.
- No runtime v4 implementation, v1/v2/v3 migration fixture expansion, v4 round-trip, replay-gate tests, A-to-B coordinator gate tests or human pilot has been completed.
- The 1,000-character cap is an engineering bound, not evidence that participants can express a useful causal model within it.
- Need ensure replay rejects a missing/duplicate/late commitment, profile/event mismatch, unknown profile, and generic-profile commitment without partial mutation.
- Need test that failed legacy migration leaves all destination state unchanged and that no legacy commitment is fabricated.
- Human discovery, causal understanding, transfer, novelty and enjoyment remain unmeasured. The external overlap in AI-assisted rule generation means novelty must be judged by participant blind causal discovery and held-out transfer, not rule generation.

### Next step
Implement the v4 recorder/lifecycle vertical slice on top of this contract: required profile on start; immutable `model_committed`; profile-aware transition validation; strict replay; v1-v3 generic-profile migration; and tests for all negative cases plus atomic failure. Update HeldOutRoom/coordinator only where required by the A-to-B profile, preserving generic behavior. Trigger CI on the exact code/test SHA and inspect job steps and decoded logs before claiming success. No paid AI API, external cost, public post/issue/PR/Discussion, reply or reaction was used.


## Session 141 — Schema v4 recorder vertical slice (2026-12-25)

The runtime implementation now advances the recorder from schema v3 to v4.

- Added required persisted protocol profiles: `generic_v1` and `a_to_b_transfer_v1`.
- Generic is the default for existing callers; generic phase behavior remains unchanged.
- Added A-to-B-only `model_committed` with trimmed `causal_claim`, `alternative_hypothesis`, and `counterfactual` fields (1–1,000 characters each).
- A-to-B cannot enter `forecast_trial` until one valid commitment exists; duplicate commitments are rejected.
- JSON exports include the protocol profile. v1/v2/v3 imports normalize to generic v1 and never synthesize a commitment.
- Lifecycle start accepts an optional profile and passes it to the recorder.
- Added focused tests for generic compatibility, A-to-B gating, blank/overlong/duplicate commitments, trimming, v4 replay, missing-commitment replay rejection and v3 migration.
- Updated the legacy export assertion to schema v4.

Commits:
- `9b092780b7f7c20fa8a0eebec7200389904f985d` — recorder implementation.
- `0767805b67b1f3dac79b6ece63086e03f5a18b0e` — lifecycle profile propagation.
- `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188` — tests.

CI:
- New Run #324 (ID `51677933686`) was created for exact test SHA `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`, but remains queued at this checkpoint. No result or test count is claimed for the v4 changes.
- Previous Run #321 verifies `ce2d2d647686dc3a8c5ae443ce20b7f01e1dc7d4`, not the v4 code. It completed 8/8 steps with 487 passed / 0 failed; decoded log length 65,297 characters; URL https://github.com/airanpaku-commits/main/actions/runs/51669678613.
- No local Godot executable was used in this session.

Limitations / next work:
- v4 replay currently checks the commitment requirement through candidate replay, but more adversarial envelope and atomicity cases remain: unknown/mismatched profile, missing start profile, malformed v4 event profile, destination state snapshots on failure, and A-to-B profile through the actual lifecycle/room coordinator.
- Add an explicit v2 and v3 migration round-trip matrix; retain v1 forecast normalization.
- The current HeldOutRoom live consent/recording integration is already implemented and should not be duplicated.
- Human causal discovery, transfer, novelty and enjoyment remain untested.


### Session 141 follow-up — replay hardening and literature scan

#### Additional runtime changes
- `788d0e3922d9270a54df7ee2df5367f06efe3b8d`: reject A-to-B sessions initialized directly in `forecast_trial`; the profile cannot bypass exploration by choosing a later constructor phase.
- `37fb49a5f4e0d5f73cce68ddff38cbac165dae50`: test the A-to-B lifecycle profile, skipped initial phase, envelope/start-event profile mismatch, missing start-event profile, and unchanged destination profile/clock/indexes after failed replay.

#### CI state
- Run #324 (ID `51677933686`) completed successfully for exact SHA `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`. Job `159745992899`; all eight job steps succeeded; decoded log length 66,678 characters; final result `503 passed, 0 failed`. The v4 generic profile, A-to-B commitment gate, duplicate rejection, v4 replay and v3 generic migration assertions explicitly passed. URL https://github.com/airanpaku-commits/main/actions/runs/51677933686. This run does not include the subsequent hardening commits.
- Run #325 (ID `51678008206`) is a documentation-triggered run for `81760d0bf3d873c8575996d8928c181d7436bad0`; it was in progress at the last check.
- Run #326 (ID `51678077937`) was queued for hardening code SHA `788d0e3922d9270a54df7ee2df5367f06efe3b8d`. No result is claimed yet for the latest code/test changes.
- Previous expected malformed-JSON negative fixture diagnostics appear in #324, followed by PASS assertions. The grep expression for SCRIPT ERROR is visible in shell command text, not an emitted Godot script error. Checkout emits a Node.js 20 deprecation warning during cleanup.

#### Public research update (searched 2026-12-25)
- Xiang et al., *Grounding Before Generalizing: How AI Differs from Humans in Causal Transfer* (arXiv:2604.24062, 2026-04-27): reports that human learners transfer causal structures after minimal exposure in the OpenLock paradigm, while RL agents require environment-specific grounding; model performance differs across text and visual conditions. This is adjacent evidence for measuring human-vs-agent transfer, not proof that this prototype is novel. https://arxiv.org/abs/2604.24062
- Chen et al., *CausalGame: Benchmarking Causal Thinking of LLM Agents in Games* (ICML 2026 / PMLR 306): evaluates LLM agents in 14 interactive causal-discovery game settings with hidden confounders, selection bias and noisy measurements. It benchmarks agent reasoning, not the player's subjective discovery experience. https://proceedings.mlr.press/v306/chen26l.html
- Lee et al., *Controlling human causal inference through in silico task design* (Cell Reports, 2024-02-27): reports a task-control framework evaluated with 126 human subjects, supporting the view that task design itself can shape causal-learning performance. https://pubmed.ncbi.nlm.nih.gov/38295800/
- Decision: add human transfer as a primary outcome and measure it separately from AI-agent causal accuracy. A future pilot should include baseline performance, transfer to a structurally related but visually/contextually changed topology, and a control condition that tests whether the apparent transfer is just memorized object mapping. Do not make novelty claims based on these papers alone.

#### Remaining limits
The latest hardening commits have not yet been covered by a completed CI run. The 1,000-character commitment bound remains an engineering cap, not a validated cognitive measure. Human discovery, transfer, novelty and enjoyment remain untested.


### Final Session 141 verification and architecture boundary

#### CI outcomes and diagnosis
- Runs #322 (`51677923071`) and #323 (`51677926919`) failed at the domain-test step, each with `486 passed, 1 failed`. Decoded logs identify the sole failing assertion as the old test expectation “legacy trace re-exports using current schema version” still expecting schema v3. This was a stale assertion after the schema bump, not a parser or runtime failure.
- Updated that assertion and added the first v4 profile/commitment tests. Run #324 (`51677933686`), exact test SHA `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`, completed 8/8 steps, decoded log 66,678 characters, `503 passed / 0 failed`.
- Added A-to-B initial-phase enforcement and replay/lifecycle adversarial tests. Run #326 (`51678077937`) verifies recorder hardening SHA `788d0e3922d9270a54df7ee2df5367f06efe3b8d`; it passed 8/8 steps with `503 passed / 0 failed`. This run preceded the matching test-file commit.
- Run #327 (`51678083057`) verifies exact test SHA `37fb49a5f4e0d5f73cce68ddff38cbac165dae50`; all eight steps succeeded, decoded log 67,367 characters, `511 passed / 0 failed`. The new skipped-initial-phase, envelope mismatch, missing start-profile, destination-state atomicity and lifecycle profile assertions explicitly PASS. URL https://github.com/airanpaku-commits/main/actions/runs/51678083057.
- Run #328 (`51678128799`) verifies documentation HEAD `a1194ada61914dbe44ccdb7f3b7d6ee1d42aafea`; all eight steps succeeded, decoded log 67,367 characters, `511 passed / 0 failed`. URL https://github.com/airanpaku-commits/main/actions/runs/51678128799.
- Expected malformed-JSON diagnostics remain confined to negative fixtures and are followed by PASS assertions. The grep text containing SCRIPT ERROR is workflow command text, not a Godot diagnostic. Checkout's Node.js 20 deprecation warning is non-fatal.

#### Verified architecture boundary
The live `HeldOutRoom` recorder currently starts in `holdout_transfer` and uses the lifecycle's default `generic_v1` profile. It is a standalone B-room participant trace, not yet a continuous A-to-B session. `SpatialRoom` does not currently start the shared recorder. Therefore the new A-to-B profile is available in the recorder/lifecycle API and tested in isolation, but the full experiment coordinator still needs to capture A exploration, commitment, transition to B, and B actions in one session. Do not simply set the B room to A-to-B: the recorder correctly rejects starting that profile after the exploration phase.

Decision: implement a small experiment-level coordinator/session owner that begins in A, owns the consented recorder, accepts the participant commitment before B is revealed, and hands the same recording lifecycle to the B room. Keep the B room's current generic standalone mode as a compatibility path. The coordinator must gate B reveal and all B mutation until commitment has been persisted. This is the next high-value integration task.

#### Research implication
The 2026 causal-transfer literature scan suggests that human transfer and AI-agent causal accuracy must be measured separately. See *Grounding Before Generalizing* (https://arxiv.org/abs/2604.24062), *CausalGame* (https://proceedings.mlr.press/v306/chen26l.html), and the human task-design study (https://pubmed.ncbi.nlm.nih.gov/38295800/). These are adjacent research, not proof of novelty for this prototype.


## Session 142 — Verified A-to-B integration boundary

Run #329 verifies exact SHA `4057c89d7314939799a7e2d9113f830737d8735f`: 8/8 job steps succeeded; decoded log length 67,367 characters; final summary `511 passed, 0 failed`. Current HEAD `5e23830` is a documentation-only child and has no matching push run. Source inspection confirms that the v4 A-to-B recorder/lifecycle contract is not yet the playable experiment: `main.gd` navigates independently to SpatialRoom and HeldOutRoom; SpatialRoom has no recorder integration; HeldOutRoom starts its own `holdout_transfer` / `generic_v1` session. A-to-B cannot be enabled by simply changing HeldOutRoom's profile because the recorder must start in `unprompted_exploration`.

Decision: introduce a shared experiment session owner. It obtains consent before recorder creation, starts A-to-B in `unprompted_exploration`, passes one lifecycle into SpatialRoom, appends the participant's immutable three-field `model_committed` event, reveals B only after append succeeds, and passes the same lifecycle into HeldOutRoom. Keep standalone generic B recording as a compatibility path. The coordinator must not receive evaluator-only labels or hidden topology. Test consent denial, event order, commitment failure atomicity, pre-commit B lock, same-session B continuation, cancellation/reload and evaluator-sentinel exclusion. Session 142 made no runtime/test changes; this section records verified architecture and next implementation boundary. See `devlog/2026-12-25-session-142.md`.


## Session 143 — Coordinator state-machine slice

Added `ExperimentSessionCoordinator` as the first executable owner of the A-to-B lifecycle. Contract:
- consent is decided once; declining creates no lifecycle or producer;
- accepted consent creates one `a_to_b_transfer_v1` session in `unprompted_exploration`;
- model commitment is appended through the lifecycle and only a successful append sets the committed flag;
- B reveal is blocked until commitment succeeds and advances the same session to `forecast_trial`;
- holdout transfer advances that same session to `holdout_transfer`;
- finish closes the one owned lifecycle.

The coordinator does not receive evaluator labels or hidden topology. It currently exposes the same lifecycle and participant event producer as fields for future room injection. It is not yet wired into `main.gd`, `SpatialRoom`, or `HeldOutRoom`; therefore no claim of end-to-end A-to-B playability is made. Standalone Generic B recording remains unchanged.

Coordinator tests were added for consent denial, no retry after a consent decision, A-to-B profile initialization, early B denial without trace mutation, invalid and duplicate commitments, one-time reveal, ordered phase transitions in one trace, and finish. Exact CI status remains pending at documentation time; do not count tests until the run's decoded log confirms the summary.


### CI verification addendum (2026-12-25)
- Run #331 (ID `51693523228`) verified coordinator-file SHA `f64b6f32f0727b3c8d4f7be7290f7cca1ef8872b`: job `159797495694`, all 8 steps succeeded, decoded log 67,567 characters, `511 passed / 0 failed`. This SHA preceded the coordinator test registration.
- Run #332 (ID `51693553674`) verified exact test SHA `cb89afebea3786da9e5ace364f87f1ac669082f3`: job `159797595431`, all 8 steps succeeded, decoded log 69,000 characters, final `527 passed / 0 failed`. The new coordinator assertions explicitly PASS for declined consent/no recorder, irreversible consent decision, A-to-B profile initialization, pre-commit B lock, valid/duplicate commitment, one-time reveal, same-session phase ordering and finish.
- The invalid JSON diagnostics are expected negative-fixture output; the run continued and ended with 527/0. Workflow grep text containing SCRIPT ERROR is command text, not a Godot diagnostic. actions/checkout@v4 Node.js 20 deprecation remains a non-fatal warning.
- Run #333 (ID `51693630570`) was queued for prototype documentation SHA `aed2554627b36854f6e48a811837ecc26ce4de40` when checked; no result is attributed to it yet.


### Follow-up documentation CI
- Run #333 (ID `51693630570`) verifies prototype README SHA `aed2554627b36854f6e48a811837ecc26ce4de40`: job `159797860893`, all 8 steps succeeded, decoded log 69,000 characters, `527 passed / 0 failed`. The coordinator assertions were again visible as PASS. URL https://github.com/airanpaku-commits/main/actions/runs/51693630570.
- Latest documentation commit at this update is `8cfcf6084b75c6ac7aea1cf910b7e641055c614e`. Run #334 (ID `51693674631`) for prototype README SHA `fe5308956af85c67e7e83262c49f8efb0008ca8a` was queued; it is not counted as verified.


## Session 144 — Consent visibility guard (2026-12-25)

The HeldOutRoom consent prompt previously drew before the participant-visible topology, so later drawing calls could paint the B topology over the prompt before the recording decision. The room now returns from drawing immediately after the undecided-consent prompt. A testable visibility predicate and two regression assertions cover hidden-before-decision and visible-after-explicit-no-recording-decision behavior. This is a standalone Generic room presentation fix; it does not implement Main-to-SpatialRoom-to-Commitment-to-HeldOutRoom Coordinator wiring.

Baseline CI before this change: Run #335, SHA 3bd7f7e, 527 passed / 0 failed. The Session 144 test commit e0671e1 is not yet CI-verified. See [Session 144 Devlog](../devlog/2026-12-25-session-144.md) for exact commits, evidence, limitations and next steps.


### Session 144 CI result
Run #338 verifies the consent-visibility regression tests at SHA e0671e1675a863055d7fe84b2afd5b85b19d3516: 8/8 job steps succeeded, decoded log 69,205 characters, 529 passed / 0 failed. https://github.com/airanpaku-commits/main/actions/runs/51702096444. Run #339 is still in progress for SHA 2c94790; it is not counted as verified. The latest main HEAD has advanced beyond both.


## CI follow-up correction (2026-12-25)
- Run #339 (ID 51702158831) completed successfully for SHA 2c9479012f7e95694183ffedfae9dc759d756500. Job ID 159825917528; all 8 steps succeeded; decoded log 69,204 characters; final summary 529 passed / 0 failed. Both new consent-topology assertions explicitly PASS. URL: https://github.com/airanpaku-commits/main/actions/runs/51702158831.
- Run #340 (ID 51702219351) is queued for SHA a494317ace294a72c14395542115d27bbb52439a (prototype README update); it is not yet verified. Current main HEAD is a494317. No test result is claimed for that exact HEAD yet.


## Latest CI completion (2026-12-25)
- Run #340 (ID 51702219351) completed successfully for SHA a494317ace294a72c14395542115d27bbb52439a. Job test ID 159826105234; all 8 steps succeeded; decoded log 69,284 characters; final summary 529 passed / 0 failed. This run covers the prototype README update and the same Session 144 code/test changes. URL: https://github.com/airanpaku-commits/main/actions/runs/51702219351.
- Current main HEAD after documentation-only commit 566d564c3cd7c716d8ce1ca49f97ca3fd12c6650 is not itself the tested SHA. No Runtime/test files changed after a494317; latest code/test content is verified by #340.


## Session 145 — Coordinator integration audit (2026-12-25)

### Question and hypothesis
Does the passing Coordinator state-machine suite mean the participant can now play one continuous A-to-B experiment? Hypothesis: no. The Coordinator exists and is tested in isolation, but scene navigation, A-room capture, commitment UI, and B-room lifecycle injection are separate integration obligations.

### Verified repository state
- Default branch: `main`; exact HEAD: `69e46848b53d351d41a112d76d738cf074408bc8`.
- Latest repository-wide Actions listing returned 340 runs; latest completed run was #340 (ID `51702219351`), push event, tested SHA `a494317ace294a72c14395542115d27bbb52439a`.
- Run #340 job `159826105234` completed all eight summarized steps: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length: 69,284 characters. Final summary: `TEST SUMMARY: 529 passed, 0 failed`. URL: https://github.com/airanpaku-commits/main/actions/runs/51702219351.
- The tail explicitly passes Coordinator consent denial/no recorder, irreversible consent decision, A-to-B profile initialization, pre-commit B lock, commitment append/duplicate rejection, one-time B reveal, same-session phase ordering and finish. Existing producer tests also pass accepted/rejected/cancelled capture, neutral object vocabulary, evaluator-intent rejection and no append on invalid inputs.
- Current HEAD `69e4684` is a documentation-only descendant of tested SHA `a494317`; no runtime/test change occurred after that SHA in the observed commit sequence.
- Repository metadata: `has_discussions=false`; all-state issue list is empty; all-state pull-request list is empty.

### Source audit
- `scripts/main.gd` navigates directly to `spatial_room.tscn` and `held_out_room.tscn`; it does not instantiate or retain `ExperimentSessionCoordinator`.
- `scripts/spatial_room.gd` constructs its graph in `_ready`, has no injected coordinator/lifecycle/producer, and its `strike`, drag-start, release and cancellation paths do not emit participant events.
- `scripts/experiment_session_coordinator.gd` correctly owns one consented A-to-B lifecycle and exposes its producer/session, but only tests call it; no scene references it.
- `scripts/held_out_room.gd` retains its existing standalone consent/recording path and creates a separate `holdout_transfer` / default generic session. It does not accept the Coordinator's lifecycle.
- `ParticipantEventProducer` only accepts neutral IDs `object_01` through `object_05`. SpatialRoom uses semantic component IDs `metal`, `cable`, `receiver`, `panel`; no explicit participant-safe mapping was found in the audited A-room code.

### Decision and rationale
Do not claim A-to-B playability from domain tests. Implement integration as a deliberate vertical slice:
1. A persistent experiment owner must survive scene changes; avoid relying on Main's scene-local lifetime.
2. Obtain explicit recording consent before creating the recorder or exposing A's recorded session.
3. Inject the same Coordinator/Lifecycle into SpatialRoom; record only participant-visible actions and qualitative observations through the producer.
4. Define and test a stable neutral mapping from A's semantic components to participant IDs. Never put semantic evaluator labels or raw physical parameters into participant events.
5. Add a participant-facing commitment screen after A exploration. Persist the three-field commitment successfully before constructing or revealing B.
6. Inject the same lifecycle into HeldOutRoom; retain standalone Generic mode only as a separate compatibility route.
7. Test scene-transition failures, repeated navigation, cancellation/abandonment, JSON reload between A and B, and one continuous ordered trace.

A further unresolved lifecycle question: Coordinator `finish()` currently closes the recording from any active state and marks it completed. Before UI integration, distinguish a successful completed transfer from participant abandonment/early exit so incomplete experiments are not misclassified as completed outcomes.

### Alternatives considered
- Reusing Main's local Coordinator instance: rejected because scene replacement frees Main and can destroy the only owner.
- Starting a new recorder in B: rejected because it splits the A commitment from B transfer and defeats the single-trace experiment.
- Reusing semantic component IDs directly: rejected because the producer deliberately accepts only neutral participant IDs.
- Exposing B and relying only on input blocking: rejected; Session 144 already demonstrated that visual disclosure is a separate threat.

### Exact changes and test/CI result
- Re-fetched repository metadata, main branch ref, repository-wide Actions runs, issue list and PR list.
- Re-fetched Main, Coordinator, SpatialRoom, HeldOutRoom, ParticipantEventProducer and test-runner source at current main.
- Re-fetched Run #340 job steps and decoded job log; no code or test file changed in this session.
- No local Godot executable was available through the connected GitHub workflow interface; no local test is claimed.
- No commit or new CI run was created in Session 145. The 529/0 result belongs to SHA `a494317`, not current HEAD `69e4684`.

### Feedback scan
- Issues: all-state REST list returned 0.
- PRs: all-state REST list returned 0.
- Therefore no issue conversation comments, PR conversation comments, review submissions or inline review threads had targets; no new stable comment/review IDs, authors, timestamps, target titles or URLs were found since the prior checkpoint.
- Repository metadata confirms Discussions are disabled (`has_discussions=false`).
- No replies or reactions were made.

### Current public engine facts
The official Godot archive currently lists Godot 4.8-stable dated 2026-12-10 and 4.9-dev1 dated 2026-12-23. The official support policy lists 4.8 as supported and 4.9 as development. CI remains pinned to 4.4.1; do not mix an engine migration into the Coordinator integration. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.

### Limitations and unresolved questions
- End-to-end scene integration is absent.
- A-room participant-safe ID mapping is not specified.
- A-room event semantics must be aligned with the producer's existing intents and resolution categories.
- Coordinator ownership across scene replacement is unresolved.
- Abandonment/early exit outcome semantics are unresolved.
- No human pilot has tested discoverability, causal understanding, transfer, enjoyment or perceived novelty.

### Next step
Implement a persistent experiment-session owner and Main entry flow first, then inject the same lifecycle into SpatialRoom. Add an explicit neutral A-room ID mapping and tests for drag/strike event parity. Add commitment UI and B construction only after the commitment append succeeds. Finally inject the same lifecycle into HeldOutRoom and test a full A→commitment→B JSON round-trip. Verify the exact code/test SHA through Actions job steps and decoded logs before claiming success. No paid AI API, external cost, public post/issue/PR/Discussion, reply or reaction was used.


## Session 146 — Completion versus abandonment (2026-12-25)

A coordinator correctness issue was fixed: the previous `finish()` accepted any active state and labeled an early exit as `completed`. Successful completion now requires state `transfer`; a separate `abandon()` closes the recording with state `abandoned`. Tests cover premature finish preserving the active trace and explicit early abandonment. This does not yet persist an outcome field in the event schema; the in-memory coordinator state is distinct, and durable abandonment semantics remain unresolved.

Runtime commit: [25b4688](https://github.com/airanpaku-commits/main/commit/25b4688f7ca78008f075d36c55edb8853a877027). Test commit: [6e32e6a](https://github.com/airanpaku-commits/main/commit/6e32e6a771bf723542b6cbd741965cb53acf4741). CI lookup for the exact test SHA returned no run at documentation time; no test count is claimed for these changes. Prior verified baseline remains Run #340, 529/0 on SHA a494317.

The A-to-B screen integration remains absent: Main does not instantiate the coordinator, SpatialRoom has no injected producer, and HeldOutRoom still owns a separate Generic recorder. No end-to-end participant session is claimed.


Session 146 CI verification: Run [#343](https://github.com/airanpaku-commits/main/actions/runs/51716801564) tested exact SHA `6e32e6a771bf723542b6cbd741965cb53acf4741`. All 8 steps succeeded; decoded log length 69,477 characters; **532 passed / 0 failed**. New premature-finish and abandonment assertions passed. The current documentation commits are descendants of the tested code SHA; no runtime/test changes followed it.



## Session 147 — Durable terminal outcomes and immediate-transfer measurement (2026-12-25)

### Verified implementation boundary
The current `ExperimentSessionCoordinator.abandon()` calls `SessionRecordingSession.finish()` and then changes only its own in-memory state to `abandoned`. The fetched `session_recording_session.gd` implementation returns the recorder and sets `_active = false`; it does not append a terminal outcome. Therefore the durable participant trace is not self-describing with respect to completed versus abandoned. A destroyed Coordinator can take the distinction with it.

Do not infer outcome from the last phase or from the fact that the recorder is closed. Introduce a versioned terminal outcome contract only after auditing the v4 event allowlist, replay invariants, JSON export and legacy migration. Required distinctions: `completed` (transfer phase reached and successful close), `abandoned` (participant voluntarily exits), and `failed` (application/system interruption). Record provenance so a participant action cannot falsely assert a successful evaluation result. Duplicate terminal calls must be rejected or idempotent by an explicit rule. Old traces must remain readable without fabricating outcomes.

### Transfer measurement decision
The primary behavioral measure should be the participant's first B intervention/prediction before B-specific corrective feedback, not merely final B success. Preserve:
- A causal model commitment captured before B exists/is revealed;
- the first B prediction and first intervention;
- the first participant-visible B observation/result;
- whether any B-specific feedback occurred before each measured action;
- attempts/time to first successful prediction or solution as a separate secondary measure.

A matched no-A-discovery baseline (or counterbalanced design) is needed to distinguish transfer from practice, familiarity and unequal task difficulty. Do not collapse immediate transfer and eventual learning into one score.

### Evidence and rationale
- Xiang et al., *Grounding Before Generalizing* (2026-04-27): https://arxiv.org/abs/2604.24062; conference paper page https://yzhu.io/publication/openlock2026cogsci/. Their OpenLock work reports immediate human transfer in the tested paradigm and target-grounding dependence for evaluated language/vision-language models. This is adjacent evidence, not a direct validation of this prototype.
- Chen et al., *CausalGame* (PMLR 306, ICML 2026): https://proceedings.mlr.press/v306/chen26l.html. Interactive game benchmark emphasizes hidden confounders, selection bias and noisy measurements; agent causal accuracy is not equivalent to human learning.
- Lee et al., *Controlling human causal inference through in silico task design* (Cell Reports, 2024-02-27): https://pubmed.ncbi.nlm.nih.gov/38295800/. Task design can affect human causal inference; the prototype therefore needs controlled task conditions and participant measures.

Alternatives rejected: Coordinator-only outcome state (not durable); infer outcome from final phase (ambiguous after crash/exit); score only final B success (conceals immediate vs feedback-dependent transfer); add an LLM judge now (unnecessary cost and potential evaluator leakage).

### Current verification
Run #345 (ID `51716891367`) verifies current main HEAD `61d046b68252ec6619e4a430366b6c266646fcc4`. Job `159873992450`, all 8 summarized steps succeeded, decoded log 69,476 characters, final `TEST SUMMARY: 532 passed, 0 failed`. Coordinator early-finish/abandonment assertions and producer privacy assertions explicitly pass. URL: https://github.com/airanpaku-commits/main/actions/runs/51716891367. This run does not prove durable outcome persistence or playable A-to-B integration.

Next: inspect v4 event schema/replay/serialization/migration; implement and test a durable terminal outcome; then persistent owner and scene integration. No participant pilot or novelty validation yet.

## Session 148 — Durable terminal outcome contract (2026-12-25)

Schema v4 now represents session termination as an ordered `session_ended` event with outcome `completed`, `abandoned`, or `failed`. It is part of the participant trace, not Coordinator-only state.

Invariants:
- Exactly one terminal event is possible because all subsequent appends are rejected.
- `completed` is accepted only in `holdout_transfer`; `abandoned` and `failed` may close any active phase.
- SessionRecordingSession appends the terminal event before detaching the recorder. If validation fails, the recording remains active.
- Replay rebuilds terminal outcome from the event stream. If the v4 JSON envelope includes `terminal_outcome`, it must agree with replay.
- Legacy v1-v3 traces cannot contain `session_ended`; old traces remain readable without fabricated terminal metadata.
- Coordinator.finish(), abandon(), and fail() persist the corresponding outcome.

This does not solve process crashes: a crash may leave a trace without a terminal event. Such a trace is unterminated/unknown until a separately designed recovery policy classifies it. Missing termination is not evidence of participant abandonment.

Runtime commits: `71e0d84`, `4ff4e1f`, `2018597`. Test commit: `b4b8e17`. CI lookup for the exact test SHA returned no run at documentation time; no result is claimed. Prior baseline Run #345 verifies SHA `61d046b` with 532 passed / 0 failed only.



### Session 148 CI failure and compatibility correction
Run #350 (ID 51731893695) tested `b4b8e17` and failed: **539 passed / 5 failed**, decoded job log 71,224 characters. All setup/import/smoke steps succeeded; domain tests failed. The initial implementation incorrectly required every completed session, including `generic_v1`, to be in `holdout_transfer`. That broke existing generic lifecycle and producer tests. The fix restricts the phase requirement to `a_to_b_transfer_v1` only (`1e23e23`) and updates producer event counts for the new terminal event (`ec62f99`). The corrected SHA has no confirmed CI run yet; do not claim it passes.



### Second CI iteration
Run #353 tested `ec62f99`: **532 passed / 3 failed** (decoded log 70,422 characters). Generic lifecycle and producer compatibility assertions now passed. Remaining failures were test expectations: generic trace length must include the terminal event; A-to-B direct lifecycle must transition into holdout_transfer before completion; and the premature-completion test must use the A-to-B profile rather than generic_v1. Fixed in test commit `1088ae8`. Its CI result is pending/unavailable; no pass is claimed.



### Session 148 final CI verification
Run #355 (ID 51732076543) verifies exact Runtime/test SHA `1088ae875bbe0b3de3d386f846979987dd519219`. Job `159923220037`, all 8 steps succeeded; decoded log length 70,850 characters; final **547 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51732076543. This includes the terminal-outcome tests and the generic-profile compatibility correction. Subsequent commits are documentation-only; final documentation HEAD is not claimed as a separately tested SHA.


## Session 149 — Scene integration re-audit (2026-12-25)

### Verified state
Run #355 (ID `51732076543`) tests exact Runtime/test SHA `1088ae875bbe0b3de3d386f846979987dd519219`: job `159923220037`, all eight steps succeeded, decoded log 70,850 characters, final `TEST SUMMARY: 547 passed, 0 failed`. This is domain-level evidence, not an end-to-end scene test. Current documentation HEAD `8036e29` is newer and not separately tested; no Runtime/test changes were made in Session 149.

Source audit at current main confirms:
- Main launches SpatialRoom and HeldOutRoom independently; it does not own or instantiate ExperimentSessionCoordinator.
- SpatialRoom builds its graph and observations locally; no participant producer/lifecycle injection is present.
- Coordinator correctly owns consent, A-to-B commitment gate, phase transitions, and terminal outcomes, but no scene references it.
- HeldOutRoom creates its own standalone recording after consent, with a new session ID and `holdout_transfer` phase; it cannot continue the A Coordinator's recording.
- project.godot has no persistent experiment-session autoload.

### Decision
Implement a dedicated A-to-B participant route rather than reusing the two standalone demo buttons. A persistent owner must survive scene changes, but an autoload alone is insufficient: the rooms must receive and use the same Coordinator. Before A recording, show explicit consent. Map A's semantic IDs (`metal`, `cable`, `receiver`, `panel`) through an explicit versioned participant-neutral mapping; never record semantic/evaluator IDs or physical parameters. Capture only participant-visible committed actions and the exact qualitative observations shown. Persist the three-part commitment before B is instantiated or revealed. Inject the same lifecycle into HeldOutRoom; preserve its standalone Generic route separately.

### Research measurement
The primary transfer outcome remains first B prediction/intervention before B-specific corrective feedback. Eventual success and attempts-to-solution are secondary. A matched no-A baseline is required to distinguish transfer from practice/familiarity. No participant data currently validates these measures.

### Current external engine facts
Official archive checked 2026-12-25 lists Godot 4.8-stable (2026-12-10) and 4.9-dev1 (2026-12-23): https://godotengine.org/download/archive/. Official policy lists 4.8 supported and 4.9 development: https://docs.godotengine.org/en/stable/about/release_policy.html. CI remains pinned to 4.4.1; migration is a separate compatibility task.

### Feedback and limitations
All-state issue and PR searches returned no results; no new comment/review targets or IDs. Discussions could not be enumerated through the available connector in this run. No replies/reactions. No human pilot, end-to-end scene test, or novelty validation exists. Exact push-run lookup for HEAD returned no run; this is not repository-wide Actions enumeration.

### Next step
Add persistent session owner and A-to-B consent entry; inject the same Coordinator into SpatialRoom. Test participant-event capture and displayed-observation parity. Then add commitment UI and same-lifecycle HeldOutRoom integration; test scene replacement and JSON reload. Verify exact Runtime/test SHA via job steps and decoded logs.


## Session 150 correction — room integration boundary (2026-12-25)

Do not treat HeldOutRoom recording as unimplemented. At main HEAD `1cf659b`, HeldOutRoom already implements explicit recording consent, creates its local SessionRecordingSession/ParticipantEventProducer only after consent, records accepted/rejected/cancelled drag resolutions with pickup-time timestamps, records participant-safe qualitative observations after presentation mapping, and has a scene-level JSON round-trip/sentinel-exclusion test. This is standalone B-room Generic recording only.

The unresolved architecture boundary is A-to-B continuity: SpatialRoom has no injected shared lifecycle or producer; Main opens rooms independently; Coordinator is not instantiated by scenes; HeldOutRoom creates its own `holdout_transfer` / `generic_v1` recorder rather than accepting the A-to-B recorder. Implement one persistent Session Owner. Add a versioned explicit mapping from A semantic component IDs to participant-neutral `object_01`–`object_05`; never derive it from dictionary iteration order or leak evaluator physics data. HeldOutRoom must distinguish standalone Generic and injected A-to-B modes, with no second recorder in injected mode. Preserve separate export consent.

Evidence: Run #358 tested SHA `8d6ca5c`, 8/8 job steps, decoded log 70,770 chars, 547 passed / 0 failed. It explicitly includes the HeldOutRoom recording integration test. Current docs HEAD is newer and not covered. See [Session 150 Devlog](../../devlog/2026-12-25-session-150.md).


## Session 151 — Integration gate revalidation (2026-12-25)

Run #359 tested exact prior main SHA `2f42d45`: all eight job steps succeeded; decoded Godot 4.4.1 log 70,771 chars; **547 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51748013500. This is the latest push run returned for that SHA, not evidence that the post-audit documentation commits are tested.

Source recheck: `main.gd` independently changes scenes to SpatialRoom or HeldOutRoom. `spatial_room.gd` owns graph/controller/projection locally and has no shared lifecycle injection. Coordinator is not instantiated by a scene. `held_out_room.gd` starts its own consented Generic recorder and has no injected A-to-B mode. `project.godot` has no persistent session owner. Preserve tested standalone Generic B behavior; do not duplicate it.

No code/test change in Session 151. The next integration must use one persistent owner and one Coordinator/Recorder across A, commitment and B. Add an explicit versioned mapping from semantic component/port IDs to participant-neutral IDs; record only committed actions and the exact observations presented to the participant. B must remain hidden until commitment append succeeds. Injected B mode must not create another recorder. Export consent remains separate. Scene-load failure must durably end the active trace rather than orphan it.

All-state issue and PR searches returned zero. Discussion access could not be confirmed through the connected GitHub metadata/tools. No human pilot or experience evidence exists. See [Session 151 Devlog](../../devlog/2026-12-25-session-151.md).


## Session 152 — Identity and lifecycle contract re-audit (2026-12-25)

Run [#360](https://github.com/airanpaku-commits/main/actions/runs/51754830921) tested exact SHA `dd5387575c71076179698216c2c7666913270325`: all 8 job steps succeeded; decoded log 70,849 characters; **547 passed / 0 failed**. This is the latest repository workflow run at this audit.

The source audit narrows the integration boundary:
- Main launches SpatialRoom and HeldOutRoom independently.
- SpatialRoom owns graph/controller locally and has no shared recording lifecycle.
- Coordinator is RefCounted and no scene constructs it.
- HeldOutRoom has consent-gated standalone Generic recording; it does not accept an injected A-to-B recorder.
- project.godot has no Autoload session owner.

Mapping detail: A has four semantic components (metal, cable, receiver, panel) and five port vertices (the cable has end_a/end_b). Define component IDs and port IDs as separate dimensions. Do not equate the five A vertices with five objects. B's participant graph uses object_01–object_05, while evaluator identifiers are deliberately separate.

Decision: do not add an Autoload alone. Implement a single persistent owner and explicit versioned mapping contract together; inject the same Coordinator/Recorder into A and B. Record resolved actions and only the qualitative observation DTO shown to the player. Injected B mode must not create a second recorder. Preserve standalone Generic B and separate export consent. A scene-load failure must persist a failed terminal outcome.

No Runtime/test changes. No local Godot execution. No participant evidence. All-state issue and PR endpoints returned empty lists; repository metadata reports Discussions disabled. See [Session 152 Devlog](../../devlog/2026-12-25-session-152.md).


## Session 153 — Participant endpoint identity (2026-12-25)

Run [#361](https://github.com/airanpaku-commits/main/actions/runs/51762576883) verifies exact SHA `62dc9867eb7b29769db75aa387164f0e0da8d042`: job `160020992531`, 8/8 steps succeeded, decoded log 70,776 characters, **547 passed / 0 failed** (Godot 4.4.1). This run verifies the Session 152 documentation HEAD; subsequent Session 153 documentation commits are not covered.

A deeper audit found that mapping component IDs alone is insufficient. SpatialRoom has four components and five port vertices; `cable/end_a` and `cable/end_b` are distinct endpoints on one component. ParticipantProjection's allowed port vocabulary does not include `end_a`/`end_b`, so A requires an explicit port mapping. More importantly, ParticipantEventProducer currently records only object IDs for an action attempt, not source/target port IDs. Two distinct endpoint interventions could therefore collapse to the same recorded object pair.

Decision: before wiring A, introduce a versioned neutral endpoint contract (object ID + port ID, source and target), validated against the participant projection. Do not serialize semantic component IDs or evaluator/physics metadata. Preserve attempt/resolution linkage, resulting revision, displayed-observation parity, standalone Generic B mode, and separate export consent.

No Runtime/test changes in Session 153. No local Godot execution. See [Session 153 Devlog](../../devlog/2026-12-25-session-153.md). Next: endpoint schema + mapping tests and legacy trace compatibility, then persistent session owner and injected A/B lifecycle.


## Session 154 — Endpoint identity correction (2026-12-25)

Run [#362](https://github.com/airanpaku-commits/main/actions/runs/51770123765) verifies exact SHA `65ae31a4e3ad8d5e762c589cff4bc43a617f5430`: 8/8 steps succeeded, decoded log 70,770 chars, **547 passed / 0 failed**. Later checkpoint `15f4398` is not covered; no push run was returned for that SHA.

A code-level correction to Session 153: endpoint loss also exists in current standalone HeldOutRoom recording. Its drag handler knows source and target ports, but `record_drag_resolution` receives only source/target component IDs and ParticipantEventProducer writes only `object_ids`. A and B endpoint-level intervention fidelity is therefore not yet demonstrated by the current tests. SpatialRoom remains uninstrumented.

Decision: versioned neutral endpoint pairs (object + port), source and target, strict allowed-pair validation, and backward-compatible replay. Old traces remain exactly as captured; do not invent endpoint data during migration. Test distinct ports on one object, unknown pairs, direction/order and JSON round-trip. Preserve participant projection privacy and standalone Generic B behavior. No Runtime/test change in Session 154; see [Session 154 Devlog](../../devlog/2026-12-25-session-154.md).


## Session 155 — Endpoint-level action identity (2026-12-25)

Question: can traces distinguish interventions on different ports of the same neutral object? The current Producer previously stored only object IDs, although HeldOutRoom's input handler had both ports. This made endpoint-level intervention identity unrecoverable.

Decision: extend schema-v4 `action_attempted` with optional `source_endpoint` and `target_endpoint` dictionaries. Each must contain exactly `object_id` and `port_id`; Producer validates against an explicit object-specific participant port allowlist and verifies endpoint objects are included in `object_ids`. A cancellation keeps source endpoint only. Existing traces without endpoint fields remain valid and are not backfilled.

Changed `session_event_recorder.gd`, `participant_event_producer.gd`, `held_out_room.gd`, and `tests/test_runner.gd`. Added producer checks for valid and invalid pairs, room trace checks for source/target ports, and cancellation target omission.

Run #363 (ID 51777545395) verifies baseline SHA `5ae3b3b`: all 8 steps succeeded, decoded log 70,771 chars, 547 passed / 0 failed. Run #367 (ID 51784766508) targets exact new test SHA `481b777` and was queued at the time of this note. No new test result is claimed. No local Godot run was performed.

Limitations: optional fields preserve legacy compatibility but old records remain endpoint-unknown. A-side semantic-to-neutral port mapping, shared Session Owner, and continuous A-to-B UI remain unimplemented. Producer is not a security sandbox. Human discovery/transfer/novelty/enjoyment remain untested.

Next: inspect Run #367's decoded log; if green, implement A-side endpoint mapping and persistent session owner without breaking standalone Generic B.


### Session 155 CI failure and correction

Run #367 (ID 51784766508) tested `481b777`; setup, checkout, Godot install, import and smoke test succeeded, while domain tests failed with **550 passed / 3 failed**. Decoded log identified the test fixture's event order: it appended an endpoint attempt at elapsed 4 before resolution and observation at elapsed 2 and 3. The recorder's monotonic-time validation correctly rejected later events. The test was reordered after existing events; fix commit `c8b90eb`. Run #369 (ID 51784866289) targets this exact fix SHA and was queued at the latest check. No new passing count is claimed.


### Session 155 second CI correction

Run #369 (ID 51784866289) tested `c8b90eb` and returned **552 passed / 1 failed**. The only failure was a stale final event-count expectation after adding the endpoint attempt; the recorder also appends a terminal event on finish, making the correct count 6. Decoded log confirms endpoint pair acceptance/rejection and room source/target/cancellation assertions passed. Corrected the count assertion in `9dd3df`; matching CI was not available at this update.


### Session 155 final endpoint verification

Run #371 (ID 51784936193), job `160092801497`, verifies exact code/test SHA `9dd3df47151645db0dcc2da8644156219a7b8282`. All 8 steps succeeded; decoded log 71,360 chars; **553 passed / 0 failed**. Explicit log assertions verify neutral source/target endpoint identities, distinct port preservation, invalid source/target pair rejection, HeldOutRoom trace endpoint fidelity, cancellation source-only recording, and final event count.

Earlier runs: #367/#368 (550/3) exposed test event chronology; #369/#370 (552/1) exposed a stale expected final count. Both were corrected in focused test-only commits. The expected malformed-JSON negative fixture diagnostics and non-fatal actions/checkout Node.js 20 warning remain. Later documentation commits are not covered by #371.


## Session 156 — SpatialRoom neutral endpoint mapping

The A-side mapping is now explicit in `SpatialRoomParticipantAdapter`: metal/contact → object_01/contact; cable/end_a → object_02/port_01; cable/end_b → object_02/port_02; receiver/contact → object_03/contact; panel/contact → object_04/port_01. Mapping is not derived from dictionary order. The adapter can record neutral drag attempt/resolution pairs and qualitative observation rows in input order. Unit tests cover both cable ends, unknown-port rejection, neutral source/target endpoints, observation order and absence of A semantic identifiers in serialized participant traces. This is an adapter boundary only: live SpatialRoom handlers are not yet wired, no A consent UI or persistent owner exists, and B still runs independently. Run #373 verified the previous HEAD (553/0); new adapter tests await CI. Public research comparison: CausalGame (ICML 2026) evaluates active causal discovery under bias/noise; Grounding Before Generalizing (2026 preprint) focuses interactive causal transfer and environmental grounding; Multiverse Mechanica (ICLR 2026) treats mechanic learning as causal counterfactual inference. These are adjacent work, not novelty proof. Sources: https://proceedings.mlr.press/v306/chen26l.html ; https://arxiv.org/abs/2604.24062 ; https://proceedings.iclr.cc/paper_files/paper/2026/hash/f9bc7653cf176075e88203d1e83e8c65-Abstract-Conference.html.


Session 156 CI correction: Run #374 on adapter commit `a296ab0` failed at 565 passed / 1 failed. The sole failure was an overbroad substring assertion: the word `cable` also occurs in the neutral intent `reattach_cable`. Endpoint mapping, drag record, and observation-order assertions passed. The test now checks JSON-quoted semantic identifiers instead. Corrected SHA awaits CI; do not count Run #374 as a passing verification. https://github.com/airanpaku-commits/main/actions/runs/51792182849.


Session 156 final verification: Run #376 tests exact SHA `adec79dd5739c35da7c9bbc15969c7d94eb62412`; 8/8 steps succeeded, decoded log 72,768 characters, **566 passed / 0 failed**. All adapter mapping, endpoint recording, observation ordering and semantic identifier exclusion assertions passed. Runs #374 and #375 exposed, respectively, an overbroad substring assertion and an over-escaped GDScript string; both were corrected. Expected malformed-JSON negative-fixture ERROR lines remain, with no SCRIPT ERROR. https://github.com/airanpaku-commits/main/actions/runs/51792310884.


## Session 157 — Persistent experiment session owner

Added `ExperimentSessionOwner` as a project Autoload so the Coordinator and ParticipantEventProducer can outlive replaceable room nodes. It exposes explicit consent, producer access only while recording, elapsed time, commitment/B/transfer/terminal lifecycle forwarding, and a reset guard. The owner does not yet provide a visible consent UI and is not yet consumed by SpatialRoom; this is lifecycle infrastructure, not a completed A-to-B flow.

Runtime/test commits: `056a7b2`, `873bb49`, `37b6d46`, `44e117e`, `cc5a755`, `e915384`. Run #383 tests exact runtime/test SHA `e9153848a529c3de08faf2440ffba9af3310b802`; it was in progress when documented, so no result is claimed. Run #377 is only the baseline: 566 passed / 0 failed on `c5aa6de`, not Session 157. https://github.com/airanpaku-commits/main/actions/runs/51799483061

Research context: CausalGame (ICML 2026) highlights that successful trajectories need not imply causal understanding and tests active experiment design under confounding, selection bias and noise (https://proceedings.mlr.press/v306/chen26l.html). Grounding Before Generalizing (2026 preprint) reports human/AI differences in target-first causal transfer (https://arxiv.org/abs/2604.24062). These motivate measuring first target prediction/intervention separately from eventual success; they do not validate this prototype.

Next: inspect Run #383, add a visible consent prompt in Main, inject the owner producer into SpatialRoom, and test mouse/touch drag outcomes plus only the qualitative observations actually displayed. Export consent remains a separate unresolved requirement.


Session 157 final CI: Run [#383](https://github.com/airanpaku-commits/main/actions/runs/51799483061) verifies exact runtime/test SHA `e9153848a529c3de08faf2440ffba9af3310b802`: 8/8 steps succeeded, decoded Godot 4.4.1 log 74,135 characters, **579 passed / 0 failed**. Thirteen owner/lifecycle assertions pass: consent decline, no producer after decline, reset, accepted consent, producer identity across room-node replacement, abandonment, commitment forwarding, B reveal gating, transfer phase and completed outcome. `SCRIPT ERROR:` appears only in the workflow grep command; two actual Godot ERROR lines are known malformed-JSON negative fixtures. No script-load diagnostic. The latest docs HEAD is not covered by this run.


### Research qualification — do not assume a universal human advantage

The NeurIPS 2026 *Reason to Play* project reports 32 human participants and behavioral learning curves for frontier large reasoning models comparable to humans on its simple grid-world rule-learning tasks: https://botcs.github.io/reason-to-play/. This is not the same task as cross-context causal transfer after interventions. Alongside *Grounding Before Generalizing* (https://arxiv.org/abs/2604.24062), it motivates a task-specific hypothesis rather than a general claim that humans always transfer better than AI. The evaluation must compare humans and agents on the same A→B environment, separately measure A discovery, model accuracy, B's first feedback-blind prediction/intervention, and eventual adaptation, and avoid treating eventual success as proof of causal understanding.


## Session 158 — SpatialRoom consent and live A recording

The Autoload owner is now used by SpatialRoom. The room builds its initial topology first, then hides the topology behind a visible Y/N recording decision. Y starts the existing owner with a versioned canonical A endpoint/edge fingerprint and injects its producer; N creates no recorder and permits unrecorded play. The room records live mouse/touch drag resolutions, source/target endpoint identities, Escape cancellation and qualitative intensity categories from the same observation array used for the displayed Strike result. Leaving A with Backspace marks an active session abandoned. Owner elapsed time is clamped to the last persisted event timestamp to preserve monotonic event ordering when a batch records multiple observations.

Run [#395](https://github.com/airanpaku-commits/main/actions/runs/51807915946) verifies exact SHA `488a6c3c0cb34d2837b5bd2058cf22d378a7ce58`: 8/8 steps, decoded log 75,409 characters, **592 passed / 0 failed**. See [Session 158 Devlog](../../devlog/2026-12-26-session-158.md).

Research comparison: CausalGame (ICML 2026 Oral, PMLR 306) evaluates active experiment design and causal explanation across 14 scenarios with hidden confounders, selection bias and noisy measurements, reporting that 29 frontier LLM agents did not reliably recover the required causal relations. It is an adjacent agent benchmark, not evidence that this prototype is novel or effective. Compare task structure carefully and measure player transfer directly: https://proceedings.mlr.press/v306/chen26l.html and https://causalgame.github.io/.

Limitations: Main→A consent is visible within SpatialRoom, but no Commitment UI or B reveal is connected. HeldOutRoom still uses its standalone recording path. Export consent/storage/recovery are not implemented. Mouse recording is wired but the new simulated input test covers touch and Escape only. No human participant evidence exists.

Next: add the player-facing three-part Commitment UI, append it to the same A trace before B reveal, inject the same owner/producer into HeldOutRoom without creating a second recorder, and test the complete Main→A→Commitment→B sequence plus separate export consent.

## Session 159 — A-to-B integration and persistence audit

The main-branch audit confirms that A recording exists, but the complete experiment does not. Main currently exposes a direct HeldOutRoom route that bypasses A and Commitment. HeldOutRoom's standalone consent method creates its own SessionRecordingSession and ParticipantEventProducer rather than accepting ExperimentSessionOwner's existing objects. It therefore cannot yet append B events to the A trace. Preserve this as an explicitly labelled standalone demo, not as transfer evidence.

A second blocking gap is durability: SessionRecordingSession.finish() returns the recorder object and clears its internal reference; the inspected Owner/Coordinator path does not invoke SessionTraceStore or a filesystem adapter. Current A recording is in-memory only. Do not call it saved/recoverable. Recording consent and export consent must remain separate; export must require a separate affirmative decision and a verified trace-store write/read-back.

The schema already supports a one-time model_committed event during unprompted_exploration with three required fields (causal_claim, alternative_hypothesis, counterfactual), each 1–1000 trimmed characters. Coordinator blocks forecast_trial until the commitment succeeds. The missing work is UI, same-owner B injection, forecast capture, and durable export—not another commitment schema.

SpatialRoom's missing-Autoload fallback currently silently switches to unrecorded play by marking the consent decision complete. This is acceptable only as a development fallback. The research route must fail closed or display an explicit demo/unrecorded choice when its Owner is unavailable.

Run [#396](https://github.com/airanpaku-commits/main/actions/runs/51808077738) verifies exact main HEAD ce638ae6d186cb8bf4ae34296fce2c523a6a3655: 8/8 job steps succeeded; decoded Godot 4.4.1 log 75,402 characters; **592 passed / 0 failed**. Two JSON parse ERROR lines are intentional malformed-input fixtures; no SCRIPT ERROR. This is the existing Session 158 code, not a test of new Runtime changes. Session 159 made no Runtime changes.

Decision: next implement a vertical slice rather than an isolated form: separate Main's A-to-B research route from standalone B demo; add the three-field Commitment UI; inject the same Owner/Producer into HeldOutRoom without new Recorder creation; capture forecast before B feedback; add separately consented durable export with read-back/recovery tests. No human transfer or novelty evidence exists yet.


## Session 160 — terminal recorder retention and export consent

ExperimentSessionOwner now caches the recorder returned by Coordinator.finish/fail/abandon. It exposes `save_completed_trace(export_consent)`, delegating to SessionTraceStore.save_trace, and `load_saved_trace(session_id)`. Saving is rejected while recording and when no terminal recorder exists. The separate consent boolean is intentionally not inferred from recording consent. The new deterministic owner test verifies declined export writes no files, affirmative export persists, and load restores the exact ordered events and terminal outcome.

Limitations: no player-facing export dialog, no real-filesystem test for this new owner orchestration, and no crash recovery for an in-memory session before the export decision. Main→A→Commitment→B and injected-owner HeldOutRoom remain unimplemented. Run #397 verifies baseline `cacbd766` at 592/0. Run [#400](https://github.com/airanpaku-commits/main/actions/runs/51822276242) verifies exact test SHA `3161f16`: all eight steps succeeded; decoded log 76,493 characters; **604 passed / 0 failed**. Owner export-consent and save/read-back assertions pass. Two malformed-JSON negative fixtures emit expected parser errors; no script error. See [Session 160 Devlog](../../devlog/2026-12-26-session-160.md).


Session 160 follow-up: a real LocalTraceFileSystem integration test was added at `97c4f871b8ee0c73743c35aaf977fae1d42f4bd3`. It performs the full terminal lifecycle, separately consents to save, reloads the user:// trace, compares the exact event array and terminal outcome, then deletes the isolated fixture. Run [#403](https://github.com/airanpaku-commits/main/actions/runs/51822481163) verifies exact SHA `97c4f87`: 8/8 steps, decoded log 77,355 characters, **614 passed / 0 failed**. Real user:// save/read-back, event equality, terminal outcome and fixture cleanup all PASS. Two malformed-JSON negative fixtures emit expected parser errors; no script error. See [Session 160 Devlog](../../devlog/2026-12-26-session-160.md).


## Session 161 — fail-closed recording gate

SpatialRoom no longer treats a missing ExperimentSessionOwner Autoload as an implicit unrecorded consent decision. The Y/N gate remains visible; Y cannot start without the owner, while N explicitly selects the unrecorded demo. Added tests for owner absence and explicit demo choice. Runtime/test commit `d177963`. CI is pending; no count is claimed yet. See [Session 161 Devlog](../../devlog/2026-12-26-session-161.md).


## Session 161 — fail-closed recording gate
SpatialRoom no longer treats a missing ExperimentSessionOwner Autoload as implicit consent to unrecorded play. The visible gate stays closed; Y cannot proceed without the owner, while N explicitly chooses the unrecorded demo. Runtime/test commit `d177963`. Run [#406](https://github.com/airanpaku-commits/main/actions/runs/51829124897) verifies that exact SHA: 8/8 steps, decoded log 77,637 characters, **617 passed / 0 failed**. Two expected malformed-JSON fixtures emit parser errors; no script error. See [Session 161 Devlog](../../devlog/2026-12-26-session-161.md).


### Session 162 — UI protocol boundary correction

Main currently exposes independent A, standalone B, and a scene-local vibration demo. The standalone B button and local phase labels must not be presented as a completed transfer experiment. Session 162 changes only the user-facing labels; same-owner A-to-B injection and Commitment remain unimplemented. See [Session 162 Devlog](devlog/2026-12-26-session-162.md).


### Session 162 CI correction

Run [#409](https://github.com/airanpaku-commits/main/actions/runs/51836195060) tested the exact UI-label Runtime commit `fe578ab43dab96d45814dad447fb5b0b4cecc9fd`. All steps except `Run domain tests` succeeded; decoded job log length was 77,725 characters. Result: **616 passed / 1 failed**. The single failure was a stale Main-scene test expecting the old misleading text `転移実験 B`; the runtime label change itself loaded and the remaining 616 assertions passed. The two JSON parser errors were the known malformed-input fixtures. Corrected the assertion to require `B単独デモ` and the explicit A-Commitment non-inheritance wording in test commit `10771425f6a6de7599954b609275dfc74511484f`. At the time of this update, commit-scoped push-run lookup had not yet returned a run for `10771425`; its CI result is unverified. No pass claim is made for the corrected test SHA.


### Session 162 corrected CI result

Run [#411](https://github.com/airanpaku-commits/main/actions/runs/51836259931) verifies exact corrected Runtime/test SHA `10771425f6a6de7599954b609275dfc74511484f`. Job `160256354995`; all eight steps succeeded (Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job). Decoded Godot 4.4.1 log length: 77,557 characters. Final result: **617 passed / 0 failed**. The corrected Main-scene assertion explicitly checks the standalone B wording and states that A's Commitment is not inherited. The only `SCRIPT ERROR:` occurrences are the workflow's grep command text; no actual script-error diagnostic appears. The two JSON parser errors from deliberately malformed-input fixtures remain expected. Checkout Node.js 20 deprecation warning is non-fatal. This verifies the corrected Runtime/test commit `10771425`; later documentation-only commits are not covered. URL: https://github.com/airanpaku-commits/main/actions/runs/51836259931.


## Session 163 — Commitment and explicit B injection

The research route now has a separate CommitmentRoom with the existing schema-v4 fields. Submission appends `model_committed` before Coordinator.reveal_b(). A valid reveal authorizes exactly one subsequent HeldOutRoom entry. The authorization is consumed at injection and cleared on terminal closure/reset. HeldOutRoom reuses the exact A SessionRecordingSession and ParticipantEventProducer; it does not create a second recorder in this mode. The Main direct B route remains a standalone demo and cannot inject an active forecast session without the one-time token.

Run #416 verifies exact Runtime/test SHA `29822b040659ca52015deb697e1213063cc72f33`; all eight workflow steps succeeded; decoded log 79,218 characters; **632 passed / 0 failed**. New tests cover invalid Commitment keeping B locked, valid Commitment ordering, same session/recorder/producer, one-time token consumption, and rejection of unauthorized direct B injection. See [Session 163 Devlog](../../devlog/2026-12-26-session-163.md).

Protocol limitation: the injected B currently appears immediately after Commitment. The player has not yet committed a forecast before seeing B's topology or feedback; events therefore remain in `forecast_trial`. Do not treat this path as a blind transfer result. Next, add a mandatory pre-feedback forecast gate, exact target coverage, a `forecast_committed` event, and a recorder-enforced transition to `holdout_transfer`. First intervention versus adaptation also remains untagged.


## Session 164 — blind pre-feedback forecast gate

The research coordinator now starts new sessions under protocol profile `a_to_b_transfer_v2`. This is intentionally distinct from v1: v1 keeps its prior lifecycle semantics for compatibility, while v2 requires a single categorical `forecast_committed` event covering exactly `object_01`–`object_05` during `forecast_trial`. The recorder rejects B actions and observations during that phase and rejects transition to `holdout_transfer` until the forecast exists. JSON replay reconstructs the same forecast and intervention-order state.

Injected HeldOutRoom presents five categorical selectors before revealing B. All five must be selected; after the forecast append and phase transition succeed, the gate is hidden and topology/observations become available. B action attempts are tagged `first_intervention` once and `adaptation` thereafter. This currently classifies attempts, not the first accepted topology-changing resolution; accepted/rejected status remains in the separate resolution event.

Run [#420](https://github.com/airanpaku-commits/main/actions/runs/51850759257) verifies exact Runtime/test SHA `468e363d4c59a69fa8c7193d11ee7dc761e2c18e`: all 8 workflow steps succeeded, decoded Godot 4.4.1 log 81,425 characters, **657 passed / 0 failed**. Run #418 failed on a duplicate visibility method (no test summary); Run #419 had 655 passed / 2 failed because the first strict implementation changed v1 lifecycle behavior. Both failures were corrected by the method fix and v2 protocol profile. See [Session 164 Devlog](../../devlog/2026-12-26-session-164.md).

The player-facing path now prevents B feedback before the five forecasts, but it does not yet collect a causal/structural forecast or confidence, nor does it provide terminal comparison/export UI. No human transfer or novelty evidence exists.


### Final documentation HEAD CI verification

Run [#421](https://github.com/airanpaku-commits/main/actions/runs/51850934094) verifies exact documentation HEAD `771b69b920ade5294e06e01257b980dfb71d5c2c`. Job `160303357794`; all eight steps succeeded; decoded Godot 4.4.1 log 81,506 characters; **657 passed / 0 failed**. The two JSON Parse errors are the known malformed-input negative fixtures. No actual GDScript script-error diagnostic appears. This closes CI verification for Session 164 documentation HEAD.


### Session 165 — accepted intervention and live topology identity

New A-to-B sessions use protocol profile `a_to_b_transfer_v3`. The previous v2 attempt-time labels and counter are preserved for replay compatibility. In v3, action attempts are unclassified; the linked action resolution records `rejected_attempt`, `first_accepted_intervention`, or `adaptation`. Only accepted B resolutions increment the accepted-intervention counter. Recorder append validation and JSON replay enforce the same ordering.

SpatialRoom no longer stores a separately authored initial topology hash. At recording consent it maps the actual live graph projection to neutral participant endpoint IDs, carries through the participant-visible positions/labels/edges, builds ParticipantProjection, and fingerprints that exact projection. Tests verify that the session-start hash equals the initial live projection and changes when a participant-visible edge changes.

Run [#439](https://github.com/airanpaku-commits/main/actions/runs/51857652214) verifies exact Runtime/test SHA `a6bec68b53d8b09f1b31f38de16039c1bafc3d4b`: 8/8 workflow steps, decoded Godot 4.4.1 log 83,363 characters, **676 passed / 0 failed**. Run #438 verifies the immediately preceding Runtime/test SHA with the same count. Earlier failures #428–#437 exposed a stale fingerprint assertion, a GDScript inferred-type parse error, and loss of v2 attempt-counter compatibility; all were corrected and the v2 replay regression test now passes. See [Session 165 Devlog](../../devlog/2026-12-26-session-165.md).

The accepted-intervention classification uses the controller's accepted resolution as the indication that a topology operation was accepted; the recorder does not independently diff full graph snapshots. Terminal forecast comparison and export-consent UI, crash recovery and human pilot remain outstanding. No human causal-transfer, enjoyment or novelty evidence exists.


## Session 166 — terminal evidence and forecast scoring contract (2026-12-26)

### Research question
How should the player-facing terminal review communicate whether the player's pre-feedback expectations matched the evidence they actually saw, without turning a limited categorical forecast into an unjustified claim of causal understanding?

### Hypothesis
A useful review must preserve the original forecast as immutable evidence, compare it only with participant-visible observations actually emitted during B, and separate prediction agreement from intervention performance and post-feedback belief revision. A single success score would conceal important differences between guessing, causal transfer and learning through adaptation.

### Verified facts and current baseline
- Main HEAD at inspection: `7869be2dd2e0fdac8f950eac399a72165203e115`. Repository-scoped commit search ordered by committer date returned this as the newest commit. Exact push-triggered workflow lookup for this SHA returned no runs.
- Latest inspected successful workflow remains Run #440 (ID `51857821501`), exact SHA `f84f1098e092327b8a521e31557fce7384234f26`, job `160325537942`. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length 83,363 characters; final line `TEST SUMMARY: 676 passed, 0 failed`. Two JSON parser ERROR lines are expected malformed-input negative fixtures; no actual GDScript script-error diagnostic. Checkout Node.js 20 deprecation warning is non-fatal. Run URL: https://github.com/airanpaku-commits/main/actions/runs/51857821501.
- Run #440 verifies the prototype README commit, not current root README HEAD `7869be2`. The connected Actions interface exposes commit-scoped run lookup but no repository-wide latest-run enumeration in this run. Therefore #440 is the latest run inspected, not asserted to be globally latest.
- The actual Owner, TraceStore, HeldOutRoom and test-runner source paths were retrieved from main. Owner already exposes terminal recorder retention, explicit-consent save and saved-trace load. TraceStore performs staged write, read-back validation, atomic replacement/recovery handling and size/entry limits. HeldOutRoom has an injected-owner forecast gate and live participant observation presentation. The missing piece is a player-facing terminal summary/export decision, not the underlying save API.
- CausalGame (ICML 2026, PMLR 306) evaluates interactive causal discovery with hidden confounders, selection bias and noisy measurements. Its report distinguishes task outcome from causal reasoning; its project page reports that only a small fraction of sessions received causal-reasoning credit even when some trajectories found useful designs. It is an AI-agent benchmark, not a human-game validation. https://proceedings.mlr.press/v306/chen26l.html and https://mbzuai-clear.github.io/projects/causalgame/.
- Lee, Heo and Lee, “Controlling human causal inference through in silico task design,” Cell Reports 43(2), published 2024-02-27, reports a task-design framework evaluated with 126 human subjects. This supports treating task design and learning efficiency as measurable experimental variables; it does not validate this prototype. https://pubmed.ncbi.nlm.nih.gov/38295800/.
- The official Godot release policy, checked 2026-12-26, lists 4.8 (December 2026) as supported and 4.4 (March 2025) as EOL. The archive lists 4.8-stable dated 2026-12-10 and 4.9-dev1 dated 2026-12-23. CI remains on 4.4.1 until a separate migration test is performed. https://docs.godotengine.org/en/stable/about/release_policy.html and https://godotengine.org/download/archive/.

### Alternatives considered
- One overall “transfer score”: rejected; it conflates prediction, intervention, adaptation and comprehension.
- Rewrite the forecast after feedback: rejected; destroys the pre-feedback evidence.
- Score against hidden evaluator physics: rejected for participant-facing feedback; it can disclose information never observed and violates the observation boundary.
- Compare only exact categorical matches: selected as the primary transparent metric. The four categories are ordered, so absolute category distance may be shown as a secondary descriptive statistic, clearly labelled as ordinal distance rather than calibrated probability or causal accuracy.
- Add confidence now: deferred. The existing forecast contains a single category per target and no confidence distribution; calibration metrics would be invalid without collecting a defensible probability/confidence representation.

### Decisions for the terminal review
1. Freeze and display the five original forecast values exactly as committed before B reveal.
2. For each target, show the actual qualitative category only when a participant-visible observation event exists. Missing observation is “not observed”, never silently scored as “none”.
3. Show exact-match count (observed targets only) as the primary descriptive comparison. If ordinal distance is added, define the category order explicitly and label it secondary; do not call either measure causal understanding.
4. Present first accepted intervention, rejected attempts and later adaptations as separate counts/timeline items. A successful intervention is not proof that the player's stated model was correct.
5. Offer a separate post-feedback belief-revision input/event. It must append after observations and must never mutate the original commitment or forecast.
6. Keep evaluator-only values, semantic component/port IDs and hidden causal parameters out of the participant review and export by default. The summary uses the same participant-facing observation DTO as the live room.
7. After terminal state, show a separate export-consent decision. Decline writes nothing. Accept invokes the existing Owner save API, then verify load/read-back and show success only after the store confirms it. Save failure must leave the user able to retry or decline; do not claim data was saved on an API error.
8. Do not add AI interpretation to this stage. First establish that players can understand and use the evidence without an AI mediator.

### Exact changes and test results
- No runtime or test files changed in this session. This is an explicit design/research session, not a completed UI implementation.
- Inspected current main metadata, newest commits, exact prior CI job steps and decoded logs; retrieved the current Owner, TraceStore, HeldOutRoom and test-runner sources.
- No local Godot execution was available through the connected GitHub interface. No new CI run was triggered because no runtime/test change was made.
- No new test count is claimed for current HEAD `7869be2`; the latest inspected passing run verifies `f84f109` only.

### Negative results and limitations
- The five forecasts are single categorical values, not probability distributions. No calibration score is justified.
- The visible observation stream may not contain a result for every forecast target. Missingness must remain explicit.
- The v3 first accepted intervention classification uses the controller's accepted resolution; the recorder does not independently diff full graph snapshots.
- The Owner save API and real filesystem persistence exist, but no terminal screen currently orchestrates the user decision and presents read-back confirmation.
- No human pilot has measured whether the summary is understandable, whether players distinguish prediction from intervention, or whether the experience is enjoyable or novel.
- No paid AI APIs, external costs or public interactions were used.

### External feedback audit
- Open issue search: 0; closed issue search: 0; all-state PR search: 0. There were no issue/PR targets, so no conversation comments, review submissions or inline review comments could have new IDs/timestamps/targets. No new external authors or URLs were found.
- Repository metadata response did not include a Discussions capability field; the prior checkpoint says Discussions are disabled. No Discussions-specific connector action was available, so this category could not be independently rechecked in this run.
- No replies or reactions were made.

### Next step
Implement the terminal review as a thin presentation layer over immutable recorder events and the existing Owner/TraceStore API. Add deterministic tests for exact-match calculation, missing-observation handling, immutable forecast preservation, post-feedback revision ordering, stage counts, export decline/no-write, affirmative save/read-back, failed-save retry and evaluator-sentinel exclusion. Then test the full Main → A → Commitment → B forecast → transfer → terminal → export path and verify the exact pushed SHA's Actions steps and decoded log.


## Session 167 — terminal review and separate export consent (2026-12-26)

### Research question and hypothesis
Can the end-of-trial screen show what the player predicted before B, what they first actually observed, and how they intervened, without allowing later feedback to rewrite the original evidence?

Hypothesis: compare each frozen forecast only against the first participant-visible observation for that target after holdout_transfer; show targets with no such observation as unobserved. Later feedback may be affected by interventions and must not silently replace the first comparison point.

### Verified facts and source inspection
- Main HEAD at start: e6cdcc75a7613a65b15cb3ef241c1e64c5b71bba. Newest-commit search returned this as latest.
- Exact push-triggered run lookup for that SHA returned no workflow runs.
- Run #440 (ID 51857821501) remains the latest successful run inspected: exact SHA f84f1098e092327b8a521e31557fce7384234f26, job 160325537942, 8/8 steps succeeded, decoded log 83,363 characters, final 676 passed / 0 failed. Steps: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. It does not cover Session 166 root README HEAD or Session 167 changes. URL: https://github.com/airanpaku-commits/main/actions/runs/51857821501.
- Source inspection found a category vocabulary mismatch: forecast uses weak, while the participant-visible observation DTO emits low (labelled “弱い”). The terminal comparison normalizes forecast weak to displayed low; this is a presentation mapping, not a change to stored events.
- Existing Owner finish, explicit save, saved-trace load and TraceStore APIs are reused. No second recorder is created.

### Decision
- Freeze original forecast events.
- Compare against the first observation_exposed event per target in holdout_transfer after the forecast event. Later observations do not overwrite that first comparison.
- Missing observation remains “未観測” and is excluded from the exact-match denominator.
- Display exact matches as descriptive observation agreement only, not causal understanding or calibrated accuracy.
- Keep rejected attempts, first accepted intervention and adaptation as separate counts.
- Add a separate terminal export decision. Decline does not call the save API. Accept saves, reloads, and compares the exact ordered event list before displaying confirmation.
- Post-feedback belief revision is not implemented in this session; it remains a separate future event.

### Exact changes
- held_out_room.gd: added F-key terminal completion for injected A-to-B sessions; terminal review derived from immutable recorder events; first-visible-observation comparison; Japanese category labels; separate save/decline controls; save/read-back verification; failure leaves a retry path.
- tests/test_runner.gd: added deterministic coverage for first-observation selection, weak-to-low display mapping, missing-observation handling and ignoring later observations for the primary comparison.
- Runtime commit: 261fa6922a3d684abdd6bf078e73e910c535defd.
- Test commit: 2cf09e68de28ba1ef28458e956355da149fa7020.
- UI-label polish commit: 56001fa64be8f6af78f83fa585b9c86faa565f66.

### Tests and CI
- No local Godot executable was available through the GitHub connector.
- Push-triggered workflow lookup for test SHA 2cf09e68de28ba1ef28458e956355da149fa7020 returned no runs at the time checked.
- No test result is claimed for Session 167. The previous 676/0 result belongs only to Run #440 SHA f84f109.
- A deterministic review-builder test is present but remains unverified until Actions runs for the exact test SHA are available.
- Existing API-level export and real-filesystem round-trip tests remain in the suite, but the new UI handlers and full F-key → finish → consent → read-back path are not yet directly tested.

### Negative findings and limitations
- First visible observation is a defensible baseline, but targets may have no displayed observation; these remain missing rather than negative.
- The weak/low mismatch is normalized only in review presentation; stored vocabularies remain unchanged for compatibility.
- Terminal flow is triggered by F; it is not an automatic completion condition.
- The review uses the first displayed observation per target, not a full causal model comparison.
- Save confirmation requires both save and read-back event-list equality. If save succeeds but read-back fails, the UI does not claim verification and offers retry.
- UI handlers have not yet been verified by CI or a human playthrough.
- No human pilot, causal-transfer, novelty, comprehension or enjoyment result is claimed.

### External feedback audit
- Open issues: 0; closed issues: 0; all-state PR search: 0. No issue/PR targets existed, so no new issue comments, PR conversation comments, review submissions or inline review threads were available to inspect. No new author, stable comment ID, timestamp, target or URL was observed.
- Repository metadata does not expose Discussions capability in the current connector response. Prior checkpoint says Discussions are disabled; no Discussions-specific action is available for independent verification this run.
- No replies or reactions were made.

### Next step
1. Obtain Actions run for exact test SHA 2cf09e68de28ba1ef28458e956355da149fa7020 and inspect all job steps plus decoded log.
2. Fix any compile/test failures before claiming the feature verified.
3. Add direct tests for terminal UI activation, export decline/no-write, successful UI save/read-back, and save/read-back failure retry.
4. Add post-feedback belief revision as a new event after observations, never mutating the original Commitment or forecast.
5. Run a full scene-level Main → A → Commitment → B forecast → transfer → terminal → export/read-back test.
6. Only after the full path is stable, conduct a small human pilot measuring forecast agreement, accepted intervention, adaptation, comprehension and enjoyment separately.

### Current public engine fact
The official Godot release policy currently lists Godot 4.8 (December 2026) as supported and 4.4 (March 2025) as EOL; the archive lists 4.8-stable dated 2026-12-10 and 4.9-dev1 dated 2026-12-23. CI remains pinned to 4.4.1 pending separate compatibility migration. Sources: https://docs.godotengine.org/en/stable/about/release_policy.html and https://godotengine.org/download/archive/.


### Session 167 CI verification update
Run #443 (ID 51870477646) verifies exact test SHA 2cf09e68de28ba1ef28458e956355da149fa7020; job 160366225489; all eight steps succeeded; decoded Godot 4.4.1 log 83,865 characters; **682 passed / 0 failed**. Run #444 (ID 51870509925) verifies UI polish SHA 56001fa64be8f6af78f83fa585b9c86faa565f66 with the same eight successful steps and 682/0. Both logs contain only the two expected malformed-JSON negative-fixture parser errors; no actual GDScript script-error diagnostic. Node.js 20 checkout deprecation warning is non-fatal. URLs: https://github.com/airanpaku-commits/main/actions/runs/51870477646 and https://github.com/airanpaku-commits/main/actions/runs/51870509925. Later documentation commits are not covered.


## Session 169 — Terminal export consent is a monotonic decision

The terminal export UI now models participant choice separately from persistence outcome. Before a choice, both controls are available. Explicit decline finalizes no-export and disables both controls. Explicit affirmative action records consent immediately and disables decline. Write/read-back failure leaves the affirmative choice in force and keeps retry available. Successful exact event-array read-back finalizes export and disables save. A later decline cannot replace a verified-success message or falsely claim no file exists.

This fixes a source-confirmed inconsistency in the prior UI, where decline only changed the status label and the affirmative/decline controls remained callable after either choice.

Runtime commit: 21835e47dc2de564b71c5129e2bc8e9fe55811b5.
Test commit: be66434b854b47c8ad4564e70d2be4784c97b9d3.

The new callback test sends F through HeldOutRoom's unhandled-input path, emits the actual decline/save Button signals, verifies decline causes no write, verifies affirmative action after final decline cannot write, simulates transient write failure, retries, checks exact read-back success, and verifies the decline callback cannot overwrite success.

Run #448 (ID 51883644845) was discovered for exact test SHA be66434b854b47c8ad4564e70d2be4784c97b9d3; job 160408644752 was queued at the latest check. No steps, decoded log or test count were available yet. Do not claim CI success until the job completes and its decoded log is inspected.

Remaining coverage: direct read-back-failure injection and full Main-to-terminal-to-export scene traversal. The current callback test uses the existing in-memory filesystem double; prior separate tests cover the real user:// round trip at Owner level. No human pilot or novelty/transfer claim.

### Session 169 verified CI
Run #448 ID 51883644845 verifies test SHA be66434b854b47c8ad4564e70d2be4784c97b9d3; job 160408644752; all eight steps succeeded. Decoded Godot 4.4.1 log: 85,953 characters; final summary 707 passed / 0 failed. Explicit PASS assertions cover F-key terminal activation, decline/no-write, rejection of a later save after decline, affirmative consent retained after transient write failure, retry success, and preventing a later decline from overwriting verified success. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic. Non-fatal actions/checkout Node.js 20 deprecation warning. URL: https://github.com/airanpaku-commits/main/actions/runs/51883644845. Documentation updates after this runtime/test SHA are not covered.


## Session 170 — Export read-back failure regression (2026-12-26)

Added a callback-level test for the post-write read-back failure branch. The test injects a read failure only at the final `user://session_traces/terminal-ui-readback.json` path, allowing staged write validation and final rename to complete before the UI's subsequent load fails. It verifies affirmative consent remains granted, export is not finalized, no success message is shown, retry remains enabled, decline remains disabled, and a later retry succeeds with exactly one final trace. Runtime code is unchanged. Test commit: `1760823a23c6b694cc7275074c0a7f7581da87f8`. At documentation time, exact push-run lookup returned no Actions run for this SHA; no test count is claimed. Previous baseline Run #448 verifies `be66434...` only (707 passed / 0 failed): https://github.com/airanpaku-commits/main/actions/runs/51883644845. Full Main-to-export scene traversal and evaluator-sentinel exclusion remain open. See [Session 170 Devlog](../devlog/2026-12-26-session-170.md).


### Session 170 verified CI
Run #451 (https://github.com/airanpaku-commits/main/actions/runs/51890094369) verifies exact test SHA `1760823a23c6b694cc7275074c0a7f7581da87f8`; job `160429263141`; all 8 steps succeeded; decoded Godot 4.4.1 log 86,985 characters; **719 passed / 0 failed**. Explicit PASS assertions cover read-back failure after a successful write, retained affirmative consent, no false success, retry enabled, decline disabled, successful retry and exactly one final trace. Two malformed-JSON negative fixtures emit expected parser errors; checkout Node.js 20 deprecation warning is non-fatal; no actual GDScript script-error diagnostic. The run verifies the test SHA, not later documentation commits. Root README/current HEAD `c39e1ad...` has no matching push run. See [Session 170 Devlog](../devlog/2026-12-26-session-170.md).



## Session 171 — Evaluator sentinel boundary test (2026-12-26)

Added a test-only regression proving that unknown evaluator-only sentinel fields are rejected atomically from participant action/observation payloads, omitted by the terminal-review output projection even when present in a copied input event, and absent from the explicitly consented serialized export. The exported canonical event sequence is reloaded and compared exactly. Runtime code is unchanged. Test commit: `54e36375ea94b478215fd61a408857d9e2d616d3`. Run #454 was still in progress when this note was written; no result is claimed. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 CI failure and correction

Run #454 (https://github.com/airanpaku-commits/main/actions/runs/51897051213) tested `54e36375ea94b478215fd61a408857d9e2d616d3`: 7/8 steps succeeded; the domain-test step failed with **733 passed / 1 failed**. The sole failure was a test-fixture vocabulary mismatch: observation producer accepts `none/low/medium/strong`, while the new test used forecast label `weak`. Corrected both the invalid-payload case and valid observation to `low` so the test isolates the unknown evaluator-field rejection. Fix commit: `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`. Its matching push workflow lookup had no run at the last poll; no result is claimed yet. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 verified CI result

[Run #456](https://github.com/airanpaku-commits/main/actions/runs/51897167371) checks SHA `4212b832362a6896d39237ec1206e59c42a6bda9`, three commits ahead of and descending from the corrected test commit `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`. Job `160451922791`; all 8 steps succeeded; decoded Godot 4.4.1 log 88,353 characters; **734 passed / 0 failed**. Explicit PASS lines verify evaluator sentinel rejection, terminal review exclusion, export exclusion, reload and exact event equality. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic; checkout Node.js 20 deprecation warning is non-fatal. The subsequent documentation HEAD is not claimed as covered by this run. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 direct test-SHA verification

[Run #457](https://github.com/airanpaku-commits/main/actions/runs/51897246349) verifies the exact corrected test SHA `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`: job `160452173431`, all 8 steps succeeded, decoded Godot 4.4.1 log 88,349 characters, **734 passed / 0 failed**. Explicit PASS lines cover sentinel rejection, terminal-review exclusion, export exclusion, reload and exact event equality. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic; checkout Node.js 20 deprecation warning is non-fatal. Run #458 was in progress on a later documentation SHA when recorded; the current root README HEAD is not claimed covered. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


## Session 172 — Full scene integration boundary (2026-12-26)

The prior evidence was fragmented across Main initialization, SpatialRoom consent, Commitment submission, injected B forecast, terminal callbacks and Owner-level filesystem persistence. Added a SceneTree integration test that drives the actual Main research-session Button, A Y/C input handlers, Commitment submit Button, B forecast submit Button, B Space/F input handlers and export Button. It then reloads through the same Autoload Owner, compares the exact ordered event arrays and deletes the isolated real `user://` trace.

Test-only commit: `63dccd56c58778b37bb8688114ea9575e49c3fad`. No Runtime or schema change. Run #460 (ID 51902790130), exact test SHA above, job `160469917165`, was queued when documented; no result is claimed. Previous verified Run #459 covers SHA `83f5586bcc8c1b2e3d13e9af58365dea5f85b6b1` only: 8/8 steps, 88,348-character decoded Godot 4.4.1 log, 734 passed / 0 failed. See [Session 172 Devlog](../devlog/2026-12-26-session-172.md).

The integration test does not yet include a physical A drag or accepted physical B intervention in the same traversal; those have separate coverage. Post-feedback belief revision remains unimplemented and must be a separate append-only event, never an overwrite of Commitment/Forecast.


### Session 172 — integration failure and Runtime fix

Run #460 tested exact scene-test SHA `63dccd56c58778b37bb8688114ea9575e49c3fad`. Seven of eight workflow steps succeeded; the domain-test step failed. The test runner printed 750 passed / 0 failed, and all new end-to-end assertions—including actual scene routing, same Owner, B forecast, terminal export, real read-back and cleanup—passed. The workflow nevertheless failed on an actual GDScript error: SpatialRoom's C-key branch called `get_viewport().set_input_as_handled()` after `change_scene_to_file` detached the old scene, leaving no viewport. Runtime fix `1ef18d6e3c27973d230674cbf94ec4be5f061808` marks the input handled before changing scenes. Run #462 (ID 51902869059), exact fix SHA, job `160470176385`, was still in progress when documented; no successful test result is claimed. See [Session 172 Devlog](../devlog/2026-12-26-session-172.md).


## Verified Runtime-fix CI result
- Run #462 (ID 51902869059) verifies exact Runtime SHA `1ef18d6e3c27973d230674cbf94ec4be5f061808`; job `160470176385`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 job log: 89,956 characters. Final summary: **750 passed / 0 failed**. The actual Main → A → Commitment → injected B → forecast → observation → F-key terminal → explicit export → real `user://` read-back → exact event equality → fixture deletion path passed. No actual GDScript `SCRIPT ERROR:` diagnostic remains.
- The two malformed-JSON negative-fixture Parse JSON errors are expected; checkout Node.js 20 deprecation warning is non-fatal.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51902869059.
- Run #462 verifies the Runtime fix and test already present at that SHA, not subsequent documentation commits.


## Session 173 — Physical A and B interactions in one scene traversal (2026-12-26)

Extended the existing Main→A→Commitment→B→terminal→export integration test to send actual touch events through A's input handler (cable end_b to panel contact), record an A observation before Commitment, then send actual mouse press/release events through B's input handler (object_04/port_02 to object_05/contact) after the five-target forecast. The test asserts an accepted A resolution in `unprompted_exploration`, an A observation before Commitment, and an accepted B resolution classified `first_accepted_intervention` in `holdout_transfer`. Existing terminal/export/read-back/exact-event-equality/cleanup assertions remain. Test-only commit: `61c858c4a50387e3ee14281c86527cc35d042d51`. At documentation time Run #465 (ID 51908829049, job `160489125849`) was in progress; no result is claimed. See [Session 173 Devlog](../../devlog/2026-12-26-session-173.md).


### Run #465 — exact physical A/B interaction test verification
- Run #465 (ID `51908829049`) verifies exact test SHA `61c858c4a50387e3ee14281c86527cc35d042d51`; job `160489125849`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 90,299 characters. Final summary: **753 passed / 0 failed**. The added assertions for accepted physical A drag before Commitment, A observation before Commitment, and accepted physical B drag classified `first_accepted_intervention` after forecast passed. No actual GDScript `SCRIPT ERROR:` or `ERROR: Failed to load script` diagnostic; the only matching text is the CI shell's grep command. The two malformed-JSON negative-fixture Parse JSON errors remain expected; checkout Node.js 20 deprecation warning is non-fatal.
- Run URL: https://github.com/airanpaku-commits/main/actions/runs/51908829049.
- This run verifies the exact test commit, not later documentation commits.


### Run #466 — prototype documentation descendant CI
- Run #466 (ID `51908898434`) verifies prototype README commit `c1e768cc4ab42d72d8c232c9529ea3bcb1ccd2bc`, a documentation descendant of the exact test commit `61c858c4a50387e3ee14281c86527cc35d042d51`; job `160489349172`; all 8 steps succeeded.
- Decoded Godot 4.4.1 log: 90,218 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the matching `SCRIPT ERROR` string appears only in the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51908898434.
- Run #466 verifies the descendant prototype README SHA, not the then-current root README or later documentation commits.


### Run #467 and current documentation workflow status
- Run #467 (ID `51908938519`) verifies prototype README descendant SHA `6575cd92e5876c07db3906b9d676c3be8fc6c5ed`; job `160489474829`; all 8 steps succeeded. Decoded Godot 4.4.1 log: 90,220 characters; **753 passed / 0 failed**. The actual A touch drag, A observation, B mouse drag and `first_accepted_intervention` assertions passed. No actual GDScript script-error diagnostic; matching text only appears in the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51908938519.
- Run #468 (ID `51908982513`) verifies prototype README descendant SHA `575d7f136a86f208eb134da2c4b3e5bf4ab190b8`; job `160489612801`. At the last poll Set up job, Checkout and Install Godot succeeded; Verify project import remained in progress and later steps were pending. No result or test count is claimed. URL: https://github.com/airanpaku-commits/main/actions/runs/51908982513.
- Current documentation HEAD at the time of this update is after Run #468's tested SHA; it is not claimed CI-covered. Repository-wide Actions REST enumeration is available and showed #468 as the newest run at the last poll.


### Run #468 verified; Run #469 pending
- Run #468 (ID `51908982513`) verifies exact prototype README SHA `575d7f136a86f208eb134da2c4b3e5bf4ab190b8`; job `160489612801`; all 8 steps succeeded. Decoded Godot 4.4.1 log: 90,226 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the only matching text is the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51908982513.
- Run #469 (ID `51909037680`) verifies exact prototype README SHA `5b39bb87dd903a7b965f00296808fa2ab4b95b2a`; job `160489790245`. At the last poll Set up job, Checkout and Install Godot succeeded; Verify project import remained in progress and later steps were pending. No test result is claimed. URL: https://github.com/airanpaku-commits/main/actions/runs/51909037680.


### Run #470 — latest verified prototype README descendant
- Run #470 (ID `51909088667`) verifies exact prototype README SHA `aeb5f13369de14c39eaffe0febdde308902a2664`; job `160489952421`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 90,299 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the only matching `SCRIPT ERROR` text is the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51909088667.
- Run #470 verifies the prototype README descendant SHA, not the later root README HEAD. Current root HEAD is not claimed CI-covered.


### Run #471 — verified latest prototype README descendant
- Run #471 (ID `51909164383`) verifies exact prototype README SHA `b3cbba27caa79bcb6f8e4bf46e23722d20c26abd`; job `160490200230`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 90,299 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the only matching `SCRIPT ERROR` text is the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51909164383.
- Run #471 verifies the prototype README descendant SHA, not the later root README HEAD.


## Session 174 — append-only post-feedback belief revision (2026-12-26)

Schema v5 adds `belief_revised` for `a_to_b_transfer_v3` only, and only during `holdout_transfer`. The event references the immutable original Commitment sequence, one or more unique ascending B observation event sequences after the committed forecast, and a monotonic revision index. It stores the revised causal claim, alternative hypothesis and counterfactual as separate 1–1000-character fields. Unknown/evaluator-only fields, A-only observations, missing observations, invalid references, pre-forecast or non-transfer revisions and non-monotonic indexes are rejected.

The Owner exposes `record_post_feedback_belief_revision`; Recorder owns the allowlist, ordering and replay invariants. Original `model_committed` and `forecast_committed` events are append-only and unchanged. Schema v1–v4 traces remain readable; v4 protocol profiles are preserved, while v4 envelopes cannot contain the v5-only event. Replay explicitly normalizes JSON-parsed numeric references back to integers so exact event equality is retained.

Tests cover pre-observation and A-observation rejection, unknown evaluator sentinel rejection, two sequential revisions, exact evidence references, immutable original Commitment/Forecast, v5 replay and v4 compatibility/rejection. This is currently an Owner/Recorder API, not player-facing UI. A full scene traversal containing a revision remains outstanding.

Run #478 initially failed 770/5 because the helper silently dropped unknown revised-model fields; corrected to reject. Runs #479–#481 each failed 774/1 because JSON replay converted integer references to floating-point Variants; diagnostics isolated the exact mismatch and the loader now normalizes these fields. Run #482 verifies exact SHA `3d3797e1061bcc0d701d366b1fa97faea1d054ce`, job `160510488422`; 8/8 steps succeeded; decoded log 92,304 chars; **775 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51915544910. No actual GDScript script-error diagnostic. See [Session 174 Devlog](../../devlog/2026-12-26-session-174.md).

Limitations: there is no UI for entering revised beliefs, no structured reason/confidence delta, no full scene test with a revision, and no human pilot. Do not claim improved causal understanding or transfer.


## Session 175 — Player-facing post-feedback belief revision (2026-12-26)

The B completion key now opens an optional revision-capture stage before the Owner closes the active recording. The panel displays the original three-part Commitment as immutable, lists only participant-visible `observation_exposed` events from `holdout_transfer` as selectable evidence, and provides separate fields for the revised causal claim, alternative hypothesis and counterfactual. The player may append a revision or skip directly to terminal review. On submission, the existing Owner API appends schema-v5 `belief_revised` while the recorder is still active; only then does the session finish. Terminal Review separately lists appended revisions and their evidence sequence references. No revision reason or confidence delta is inferred or stored.

The full Main → A physical topology change/observation → Commitment → B blind forecast → accepted B physical intervention → B observation → player-facing revision → terminal review → explicit export → real `user://` save/read-back → exact ordered event equality → cleanup test now covers this path. It asserts the revision references the selected B observation and that the original Commitment and Forecast payloads remain exactly unchanged.

### CI evidence
- Run #484 (ID `51921591750`) verifies Runtime/UI commit `cf78d9cd300058ac96179258f6cb9a2440ab5f0e`; job `160529852700`; all 8 steps completed, but Run domain tests failed. Decoded Godot 4.4.1 log: 90,564 characters; **736 passed / 6 failed**. The existing tests still expected F to open Terminal Review directly, while the new UI correctly opened the revision stage first. Two test callbacks then accessed null export buttons, and the unfinished test sessions contaminated later fixtures. These were test-flow updates required by the new stage, not evidence of a Runtime parsing failure. The log contained actual Nil-property script errors caused by those stale tests. URL: https://github.com/airanpaku-commits/main/actions/runs/51921591750.
- Test commit `9229960fc4beb286e964b3a4842b7ffd5929d767` updates the export callback fixtures to explicitly skip revision and extends the full scene traversal to select a B observation, submit revised model fields, assert one appended revision, verify the selected evidence reference, and compare original Commitment/Forecast payloads byte-for-byte at the Variant level.
- Run #485 (ID `51921619196`) verifies that exact test SHA; job `160529940441`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded Godot 4.4.1 log: 93,355 characters; **785 passed / 0 failed**. Explicit PASS lines confirm the F-key revision stage, evidence selection, append, original Commitment/Forecast immutability, export and exact read-back. No actual GDScript script-error or failed-script-load diagnostic. Two malformed-JSON negative-fixture Parse JSON errors remain expected; checkout Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51921619196.

### Limitations and next steps
- The UI currently asks for the revised causal claim, alternative hypothesis and counterfactual; it does not capture a structured reason for change or confidence delta.
- The evidence list includes participant-visible B observations, but the interface does not yet explain the causal relevance of each selected observation or support a richer annotation.
- The current revision form is optional; skipping leaves no `belief_revised` event and proceeds to terminal review.
- Human playthrough and pilot remain absent. Causal understanding, transfer, discoverability, enjoyment and novelty are not established.
- Next: evaluate usability with a small pilot, improve evidence selection/annotation only if participants need it, and separately validate Godot 4.8 compatibility. Do not claim novelty or transfer before participant evidence.

### Current public Godot facts (checked 2026-12-26)
Godot 4.8 is the current stable release (10 December 2026); 4.9-dev1 is a development preview (23 December 2026). The official support policy lists 4.8 and 4.7 as supported, 4.6 partial, and 4.5/4.4 EOL. CI remains pinned to 4.4.1 pending a separate compatibility migration. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.

### External feedback audit
All-state issue searches returned open=0 and closed=0; all-state PR search returned 0. No issue or PR targets existed, so there were no conversation comments, PR reviews or inline review threads/IDs/authors/timestamps/URLs to inspect. Repository metadata confirms `has_discussions=false`. No replies or reactions were made.

### Commit ledger
- `cf78d9c` — add player-facing post-feedback revision capture before terminal closure.
- `9229960` — test revision capture through the complete scene and export flow.


## Session 176 — revision-stage negative paths and skip integrity (2026-12-26)

The revision capture remains optional. Scene-level tests now exercise two invalid submission paths: no selected B evidence, and selected evidence with all revised-model fields empty. Both must leave the revision stage active and append no `belief_revised` event. The valid submission path then continues and retains the existing assertions for one appended revision, selected evidence references, immutable original Commitment/Forecast, terminal review, export and exact read-back.

Separate skip fixtures assert that skipping creates no revision event. The export retry fixture now reloads the skipped trace and compares the exact ordered event sequence. Test commit: `54e12d50094caafbc3f611c9215445d1b48624b0`.

Run #487 (ID `51927798636`) verifies the exact test SHA; job `160549692963`; all 8 steps succeeded. Decoded Godot 4.4.1 log: 94,173 characters; **793 passed / 0 failed**. No actual GDScript script-error diagnostic; two malformed-JSON negative-fixture parser errors are expected and the checkout Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51927798636. Later documentation commits are not covered by this run. See [Session 176 Devlog](../../devlog/2026-12-26-session-176.md).

Run #488 additionally verifies prototype README descendant SHA `7ebaf8dc4116a115eeb9f76040cec774beb3e74d`; job `160549878452`; 8/8 steps succeeded; decoded log 94,103 characters; **793 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51927858618. This is documentation-commit coverage, not coverage of the latest root README HEAD. See [Session 176 Devlog](../../devlog/2026-12-26-session-176.md).


## Session 177 — Frozen forecast in post-feedback revision

The optional revision stage now renders the canonical five-target `forecast_committed` payload beside the original immutable Commitment. The display is read-only and derives from the recorder event, not mutable selectors or a recomputed local value. The full scene regression checks the immutable label and exact category for each of the five targets; existing post-revision checks continue to assert that original Commitment and Forecast payloads are unchanged. Test SHA `4a5df866c7dc811e1e5f4a57e261fe020a84f1e3`; Run #492 verifies it with Godot 4.4.1, all 8 steps successful, **800 passed / 0 failed**. Decoded log: 94,790 chars; no actual GDScript error; two malformed-JSON negative-fixture errors and Node.js 20 deprecation warning are non-fatal. https://github.com/airanpaku-commits/main/actions/runs/51934448188. Run #491 for runtime-only SHA `ad8fa35615aae9f5f612e98830d700ead1f0e7db` was still in progress when this note was written; verify before claiming its result. See [Session 177 Devlog](../../devlog/2026-12-26-session-177.md).


### Runtime commit CI confirmation — Run #491
- Run #491 (ID `51934437490`) verifies exact runtime commit `ad8fa35615aae9f5f612e98830d700ead1f0e7db`; job `160570646350`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 94,173 characters; **793 passed / 0 failed**. The only occurrences of `SCRIPT ERROR:` and `ERROR: Failed to load script` are in the CI grep command itself, not Godot diagnostics. Two malformed-JSON negative-fixture parser errors are expected; Node.js 20 deprecation warning is non-fatal.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51934437490.
- Run #491 verifies the runtime-only SHA. Run #492 separately verifies the test SHA `4a5df866c7dc811e1e5f4a57e261fe020a84f1e3` with **800 passed / 0 failed**.


### Documentation CI confirmation — Runs #493 and #494
- Run #493 (ID `51934546009`) verifies prototype README SHA `ef8db1834dc38971542cc65da780772bc643178e`; job `160571001919`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,860 chars; **800 passed / 0 failed**. No actual GDScript error. URL: https://github.com/airanpaku-commits/main/actions/runs/51934546009.
- Run #494 (ID `51934577204`) verifies prototype README descendant SHA `5da9321be2e8fbd6ffd5ef70eab84882b880ecea`; job `160571106990`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,869 chars; **800 passed / 0 failed**. No actual GDScript error; two malformed-JSON negative-fixture parser errors are expected; Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51934577204.
- Run #494 does not verify the later root README commit. Exact push lookup for current root README HEAD should be checked separately.


### Evidence-list keyboard and scrolling affordances; Run #495–#497
The evidence list is now explicitly placed in a vertical `ScrollContainer` using automatic vertical scrolling, and each evidence `CheckBox` explicitly uses `Control.FOCUS_ALL`. The full-scene test asserts the scroll container mode and keyboard focusability of every offered evidence control. This verifies the control properties, not human usability or screen-reader behavior.

- Run #495 (ID `51934653908`) verifies prototype README SHA `860b49c34534cd2d32a8f80b00548e32eaae5767`; job `160571349477`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,869 chars; **800 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51934653908.
- Run #496 (ID `51934723374`) verifies runtime SHA `9d49a1afa3ca7429720cedfe55ddc60a8d98cc4f`; job `160571570956`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,795 chars; **800 passed / 0 failed**; no actual GDScript error. URL: https://github.com/airanpaku-commits/main/actions/runs/51934723374.
- Run #497 (ID `51934731382`) verifies exact accessibility test SHA `89e69a6b0ac9efa8e73252b12ce88ce2c833b95f`; job `160571597201`; all 8 steps succeeded; decoded Godot 4.4.1 log 95,466 chars; **807 passed / 0 failed**; no actual GDScript error. URL: https://github.com/airanpaku-commits/main/actions/runs/51934731382.
- The standard checkout Node.js 20 deprecation warning remains non-fatal. No 4.8 migration test was run; CI baseline remains 4.4.1.


## Session 178 — Godot 4.8 compatibility matrix (2026-12-26)

### Research question and hypothesis
Can the current Experiment 001 project import, launch and pass the same domain/integration suite on the supported Godot 4.8 stable release while retaining the pinned 4.4.1 baseline? Hypothesis: the current GDScript project is compatible with both versions; verify rather than infer from minor-version compatibility policy.

### Verified public facts
- Godot's official archive lists 4.8-stable released 2026-12-10 and 4.9-dev1 dated 2026-12-23: https://godotengine.org/download/archive/.
- The official release policy currently marks 4.8 and 4.7 supported, 4.6 partial, and 4.5/4.4 EOL: https://docs.godotengine.org/en/stable/about/release_policy.html.
- chickensoft-games/setup-godot@v2 parses strict semantic versions requiring major.minor.patch; source: https://github.com/chickensoft-games/setup-godot/blob/v2/src/utils.ts. The stable 4.8 release must be requested as 4.8.0, which the action maps to the 4.8 stable download.

### Alternatives and decision
- Keep 4.4.1 only: rejected as the sole verification baseline because Godot 4.4 is EOL.
- Replace 4.4.1 immediately with 4.8: rejected because migration should not remove a known baseline before cross-version evidence.
- Run a two-version matrix: selected. Both versions run the same import, smoke and domain/integration commands independently, with fail-fast disabled so one result does not hide the other.

### Exact changes
- Commit 772501d initially added a matrix with versions 4.4.1 and 4.8. Run #499 exposed that setup-godot@v2 rejects the shorthand 4.8 before engine installation.
- Commit 5798469 corrected the matrix value to 4.8.0; no prototype Runtime or test source changed.

### Actual CI evidence
- Run #499, ID 51941152959, exact SHA 772501d250b0404bc10f3a8a0aca5a7869aac170: Godot 4.8 job failed at Install Godot with Invalid version: 4.8; all subsequent steps skipped. The separate 4.4.1 job completed all 8 steps and its decoded 95,407-character log reports 807 passed / 0 failed. This was a CI configuration failure, not a project compatibility failure. Run: https://github.com/airanpaku-commits/main/actions/runs/51941152959.
- Run #500, ID 51941198764, exact SHA 57984691e8bd1578a071f57bc6e5f2b780add8b6: both matrix jobs completed all 8 steps successfully. Godot 4.8.0 job ID 160591945263, decoded log 95,165 chars, 807 passed / 0 failed. Godot 4.4.1 job ID 160591945576, decoded log 95,407 chars, 807 passed / 0 failed. Both jobs passed Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Neither decoded log contains an actual GDScript script-error or failed-script-load diagnostic. Run: https://github.com/airanpaku-commits/main/actions/runs/51941198764.

### Findings and limitations
- The current project imports, starts the main scene and passes all 807 automated tests under both Godot 4.4.1 and Godot 4.8.0 in this CI environment.
- This is automated Linux headless compatibility evidence, not proof of desktop/mobile rendering, input behavior, export templates, plugins, or human-facing UI parity on every platform.
- Keep 4.4.1 as the explicit legacy baseline for now; 4.8.0 is now the supported stable validation target. A later migration can remove 4.4.1 only after broader platform validation.
- Keyboard focus order, screen-reader behavior, small-window layout, long evidence-list usability and human pilot remain untested.
- No paid AI API, external cost, public issue/PR/discussion/comment/reply/reaction, or external publication was used.

### Next step
Add deterministic assertions for focus traversal and panel behavior at constrained viewport sizes where the scene test can verify actual Control geometry and focus transitions. Then conduct manual accessibility/usability review and plan a consented pilot; automated focus properties must not be presented as accessibility compliance.


### Session 179 — revision focus and viewport behavior
- The post-feedback revision UI now builds a cyclic explicit focus graph over dynamic B-observation checkboxes, the three revision TextEdits, submit and skip. Both next and previous NodePaths are tested for every control.
- The revision panel uses a centered viewport-derived rectangle, capped at 850x490 logical pixels with a 12-pixel inset when space permits. It recalculates on viewport size changes. The ScrollContainer minimum size follows the available panel size.
- Deterministic geometry checks cover 320x240, 640x480, 1024x768, 1920x1080 and zero-size inputs. The integration test checks that the live panel applies the helper's geometry.
- Run #502 and #503 exposed a stale `panel.add_child` reference after the panel variable was renamed. Run #504 verifies the focused fix SHA `c842f09e5a4d6e66f80223cd8c5b2a8f95190e72`: Godot 4.4.1 job 160611699249 and Godot 4.8.0 job 160611699485 both passed all 8 steps and reported 851/0. Logs: 99,788 and 98,998 characters. https://github.com/airanpaku-commits/main/actions/runs/51947512537
- Scope limitation: explicit focus-neighbor wiring is not proof of real Tab/Shift+Tab dispatch, screen-reader semantics or accessibility compliance. Geometry helper tests are not full visual tests; child minimum sizes, running-window resize, clipping and platform parity still need manual/integration review.
- Next: test actual focus dispatch and running viewport resize where deterministic, inspect overflow, then manual desktop/mobile usability review. Keep the 4.4.1/4.8.0 CI matrix.


### Documentation CI follow-up
Run #505 tested Prototype README descendant SHA `6d4ed72799325d8bda6c99c9f45a6261c1ffd0b8`: Godot 4.4.1 job `160612120674` (99,788-character decoded log) and Godot 4.8.0 job `160612120450` (99,076-character decoded log) each completed 8/8 steps and reported 851 passed / 0 failed. Two malformed-JSON negative-fixture errors were expected; Node.js 20 deprecation warning was non-fatal. Final Root README HEAD is later and has no exact push-triggered run.


### Session 180 — Revision viewport child sizing
The revision ScrollContainer no longer receives a fixed 840x480 minimum. After it is added to the panel, the viewport-derived layout is applied again so the scroll region follows the panel's constrained dimensions. The full-scene integration test temporarily resizes the live viewport to 320x240, waits for the size-change callback, and checks both panel and scroll minimum sizes before restoring the original viewport. This addresses a concrete contradiction between the prior responsive panel helper and the fixed child minimum. Run #506 tested Runtime SHA c6694607b24ea370d2cd019187c83a0e82c11265 with 851/0 on both Godot 4.4.1 and 4.8.0; Run #507 tested exact integration-test SHA a5534cbf3cebb866af6a981ab66d4967dce5cde4 with 853/0 on both versions. Headless geometry assertions do not prove rendered text is unclipped or usable on real devices.


### Session 181 — actual synthetic keyboard dispatch
The full revision scene integration test now focuses the first evidence CheckBox, dispatches a synthetic Tab through Input.parse_input_event, and asserts that GUI focus moves to the next configured control; it then dispatches Shift+Tab and asserts focus returns. Exact test SHA e72f71b9ec159c044b3fc2f2a626c16d648676ca passed 856/0 on both Godot 4.4.1 and 4.8.0 in Run #509. This proves the headless SceneTree dispatch path, not OS keyboard integration, visible focus feedback, screen-reader semantics, or accessibility compliance. See devlog/2026-12-26-session-181.md.


### Documentation follow-up — Run #510
Run #510 (ID 51961021102) verifies Prototype README SHA bbfe22a1aef034f54dbb71fe1fc5b333b26e3d48. Both matrix jobs completed all 8 steps. Godot 4.8.0 job 160654075275 decoded log 99,505 characters; Godot 4.4.1 job 160654075489 decoded log 100,221 characters; both report 856 passed / 0 failed. No actual GDScript script-error or failed-script-load diagnostic. Two malformed-JSON negative-fixture parser errors are expected; checkout Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51961021102. This run verifies the Prototype README SHA, not later Root README updates.


## Session 182 — Live viewport resize validation (2026-12-27)

The full-scene revision UI test now changes the active viewport sequentially through 320x240, 640x480, 1024x768 and 1920x1080. After each resize it waits two process frames and checks the live panel geometry, scroll minimum size, and scroll global rectangle containment within the panel; it then restores and verifies the original viewport geometry. Runtime and event schema are unchanged. Test commit: 9d18774af1691cada9dd638df68b72f036699410. Run #512 (51967942248) verifies that exact SHA: both Godot 4.4.1 and 4.8.0 completed all 8 steps and report 871 passed / 0 failed. Decoded logs: 101,681 chars (4.4.1) and 100,972 chars (4.8.0). Two malformed-JSON negative-fixture parser errors are expected; checkout Node.js 20 warning is non-fatal. This is a headless global-bounds proxy, not proof of text readability, all child minimum-size fit, OS-level display behavior, screen-reader support, platform parity, or human usability. See [Session 182 Devlog](../../devlog/2026-12-27-session-182.md).

### Verified CI follow-up — Run #512
Run #512 (ID 51967942248) verifies exact test SHA 9d18774af1691cada9dd638df68b72f036699410. Both jobs completed all 8 steps: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Godot 4.8.0 job 160675965898: decoded log 100,972 characters, 871 passed / 0 failed. Godot 4.4.1 job 160675966150: decoded log 101,681 characters, 871 passed / 0 failed. No actual GDScript script error or failed-script-load diagnostic. Two malformed-JSON negative-fixture parser errors are expected; actions/checkout@v4 Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51967942248. This run verifies the test commit, not the later documentation commits.
