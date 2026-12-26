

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


## Session 138 — Schema-v4 implementation path recovery (2026-12-25)

### Question and hypothesis
Can the v4 migration be implemented safely now that the actual source and test-runner paths are known? Hypothesis: the prior blocker was partly retrieval-path discovery, not absence of source. The code path is now verified, but v4 changes still need a narrowly staged implementation and exact CI verification.

### Verified repository state
- Repository-scoped commit search ordered by committer date identifies main HEAD as `79352f37144c48e96204d8edaf9eaf81df616447` (Session 137).
- Source: `prototypes/exp-001-godot/scripts/session_event_recorder.gd`, blob `61b519df2450f4cbb2145303008802890ec84692`.
- Lifecycle: `prototypes/exp-001-godot/scripts/session_recording_session.gd`, blob `4e10bcd657b97e9df1500813b01d9db0a34baef2`.
- Test runner: `prototypes/exp-001-godot/tests/test_runner.gd`, blob `86edb7eaef5b1226ab7c6b0dd29df0a9dd70758c`. It is a SceneTree runner; recorder integrity tests begin at line 1422 and consent lifecycle tests at line 1651.
- The recorder currently declares schema version 3; accepts serialized versions 1, 2 and 3; uses a closed event allowlist; and replays through `candidate.append_event`. The v1 forecast conversion is already version-scoped.
- The current test runner explicitly asserts legacy export schema version 3. That assertion and the legacy v1/v2/v3 fixtures must be updated deliberately when v4 lands; changing only the recorder constant would create a misleading or failing suite.
- `SessionRecordingSession.start(recording_consent, session_id, phase, start_payload)` currently has no profile parameter. Consent is checked before recorder creation.
- `project.godot` declares neither a pinned engine version nor a desktop/Web target.

### CI reinspection
- Re-fetched Run #316 job `159369159382`. All 8 summarized steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded log length: 65,297 characters. Final summary: `TEST SUMMARY: 487 passed, 0 failed`.
- Exact tested code SHA: `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`; Run #316 does not verify current HEAD `79352f3`.
- The log tail explicitly passes consent denial, consented lifecycle, accepted/rejected/cancelled producer paths, object_06/07/08 rejection, observation allowlist rejection, and no append on rejected producer inputs. The actions/checkout@v4 Node.js 20 warning occurs during cleanup.
- Commit-scoped push lookup for current HEAD returned no workflow runs. This connector surface did not provide a repository-wide latest-run listing in this run; #316 is the latest run inspected, not asserted to be globally latest.

### Decision and rationale
- Recovered the actual paths rather than continuing to guess. This corrects the Session 137 statement that test/workflow paths were not located: the test runner is now known; the workflow YAML path remains unlocated.
- Do not make a one-line schema bump. The v4 change must be staged across recorder, lifecycle API, test runner and design docs. Preserve v1/v2 forecast migration, introduce v3 as an explicit legacy input, normalize legacy start events to a named generic profile, and never synthesize `model_committed`.
- Keep profile-scoped behavior: generic sessions retain existing phase transitions; only the A-to-B profile requires a single immutable commitment before entering `forecast_trial`.
- No runtime code was changed in this session. The connected GitHub interface supports repository file writes but does not provide a local Godot execution environment; pushing an untested migration as a blind edit would risk corrupting the compatibility contract. This is an explicit no-code-progress result, not a test success.

### Feedback scan
- Open issues: 0; closed issues: 0; all-state PR search: 0. No issue or PR targets existed, so there were no conversation comments, review submissions or inline review threads to compare by stable ID/timestamp. No new external authors, timestamps, target titles or comment URLs were found.
- Repository metadata returned in this run does not expose `has_discussions`; Discussions status/comments are unverified. No replies or reactions were made.

### Limitations and unresolved questions
- The workflow YAML path and repository-wide newest Actions run remain unverified.
- No local Godot execution, v4 code change, v4-specific test, or current-HEAD CI was performed.
- Decide the exact generic and A-to-B profile identifiers and final bounded commitment field limits before code changes. Ensure replay checks the profile from the first event and rejects envelope/event disagreement.
- Add v3 fixture coverage explicitly; the existing tests cover v1 and v2 imports and v3 round-trip, while the current schema-v3 direct event tests need to become v4 expectations.
- Human discovery, causal understanding, transfer, novelty and enjoyment remain untested.

### Next step
Implement a small v4 vertical slice: add profile to session start through the lifecycle API; add the A-to-B-only immutable `model_committed` event and replay index; normalize v1-v3 imports to the generic profile without fabricating commitments; update test fixtures and legacy export assertions. Push the exact code/test commit, then inspect the triggered run's actual steps and decoded Godot log. Keep the v3 allowlist unchanged. No paid AI API, external cost, public post/issue/PR/Discussion, reply or reaction was used.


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


### Session 140 — v4 commitment contract

Schema-v4 design is now fixed: required profiles `generic_v1` and `a_to_b_transfer_v1`; A-to-B requires one immutable `model_committed` event in `unprompted_exploration` before transition to `forecast_trial`. Required trimmed fields are `causal_claim`, `alternative_hypothesis`, and `counterfactual`, each 1–1,000 characters. Generic sessions preserve current behavior. v1-v3 imports normalize to `generic_v1` without synthesizing participant commitments; v3's closed allowlist remains unchanged. Recorder replay must enforce the same rules, and failed migration must be atomic. This is a design decision only; runtime code and tests are unchanged. See [Session 140](devlog/2026-12-25-session-140.md) and [technical design](experiments/exp-001/technical-design.md).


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


## Session 142 — Final Session 141 CI and integration audit

Run #329 (`51678249201`) completed successfully for exact SHA `4057c89d7314939799a7e2d9113f830737d8735f`: job `159747043791`, all eight steps succeeded, decoded log 67,367 characters, `511 passed / 0 failed`. The current main HEAD `5e23830` is a documentation-only child and has no matching push run. Source audit confirms SpatialRoom and HeldOutRoom remain independent scene paths: SpatialRoom has no recorder integration; HeldOutRoom records a standalone `holdout_transfer` / `generic_v1` session. No shared coordinator exists. The next implementation is a consented A-to-B session owner that records A, persists Commitment before revealing B, then passes the same lifecycle into B. No runtime change or new test was made in Session 142. See [Session 142 devlog](devlog/2026-12-25-session-142.md).


## Session 143 — Coordinator state-machine slice

Current main audit began at `77b49faf4f43a541b241296c6319e1b954959b9d`. Latest completed Actions run was #330 (ID `51686967552`), exact SHA `e596307703e0797170c2729cc5fd54da0011614b`: job `159775788259`, all 8 steps succeeded, decoded log 67,374 characters, final `511 passed, 0 failed`. Runs #331 and #332 were queued after the new coordinator and test commits; neither is counted as a pass here.

Added `scripts/experiment_session_coordinator.gd` as a domain-level A-to-B state machine and registered coordinator tests in `tests/test_runner.gd`. It gates explicit consent, starts one `a_to_b_transfer_v1` lifecycle in `unprompted_exploration`, accepts the three-part commitment, blocks B reveal before a valid append, advances through `forecast_trial` to `holdout_transfer`, and finishes the same lifecycle. Tests cover declined consent, irreversible consent decision, early B denial without trace mutation, invalid/duplicate commitment, one-time B reveal, ordered same-session transitions and finish.

Important limitation: this is not yet the playable scene integration. `main.gd` still exposes independent demo/room navigation; `spatial_room.gd` has no coordinator injection or participant event producer; `held_out_room.gd` still owns its standalone generic recording path. The new coordinator is not yet passed to either room, and no commitment UI or B scene handoff is wired. No local Godot execution was performed. CI for the exact test SHA is pending.

Current engine reference: [Godot archive](https://godotengine.org/download/archive/) lists 4.8-stable (2026-12-10) and 4.9-dev1 (2026-12-23); [release policy](https://docs.godotengine.org/en/stable/about/release_policy.html) marks 4.8 supported and 4.4 EOL. Keep the existing 4.4.1 CI stable during this vertical slice; test 4.8 separately.

See [Session 143 devlog](devlog/2026-12-25-session-143.md).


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


## Session 145 — Coordinator-to-room integration boundary (2026-12-25)

A fresh repository-wide Actions query found 340 runs; Run #340 is the latest run at this checkpoint. Its exact tested SHA is `a494317ace294a72c14395542115d27bbb52439a`, not current main HEAD `69e46848b53d351d41a112d76d738cf074408bc8`. The run completed all 8 summarized steps and the decoded log ends with `TEST SUMMARY: 529 passed, 0 failed`. This verifies the Session 144 consent-visibility regression code/tests, not any future Coordinator-to-room wiring. See [Run #340](https://github.com/airanpaku-commits/main/actions/runs/51702219351) and [Session 145 devlog](devlog/2026-12-25-session-145.md).

A source-level integration audit confirms the Coordinator is still a domain-only state machine: `main.gd` opens SpatialRoom and HeldOutRoom independently; SpatialRoom has no recorder/lifecycle injection and its drag/strike handlers do not call ParticipantEventProducer; the Coordinator is not referenced by Main or either room. Its 529-test CI coverage therefore proves state-machine behavior, not playable end-to-end A-to-B transfer.

The next integration must preserve one coordinator-owned lifecycle across scenes, capture A actions/observations, persist the participant's commitment before B is created or shown, then continue the same trace in B. A neutral mapping from SpatialRoom's semantic component IDs (`metal`, `cable`, `receiver`, `panel`) to the participant vocabulary (`object_01`–`object_05`) is still unspecified and must be explicit rather than leaking semantic/evaluator identifiers. No runtime changes were made in Session 145; this is a verified no-code-progress checkpoint, not a successful integration claim.


## Session 146 — Completion versus abandonment (2026-12-25)

A coordinator correctness issue was fixed: the previous `finish()` accepted any active state and labeled an early exit as `completed`. Successful completion now requires state `transfer`; a separate `abandon()` closes the recording with state `abandoned`. Tests cover premature finish preserving the active trace and explicit early abandonment. This does not yet persist an outcome field in the event schema; the in-memory coordinator state is distinct, and durable abandonment semantics remain unresolved.

Runtime commit: [25b4688](https://github.com/airanpaku-commits/main/commit/25b4688f7ca78008f075d36c55edb8853a877027). Test commit: [6e32e6a](https://github.com/airanpaku-commits/main/commit/6e32e6a771bf723542b6cbd741965cb53acf4741). CI lookup for the exact test SHA returned no run at documentation time; no test count is claimed for these changes. Prior verified baseline remains Run #340, 529/0 on SHA a494317.

The A-to-B screen integration remains absent: Main does not instantiate the coordinator, SpatialRoom has no injected producer, and HeldOutRoom still owns a separate Generic recorder. No end-to-end participant session is claimed.


Session 146 CI verification: Run [#343](https://github.com/airanpaku-commits/main/actions/runs/51716801564) tested exact SHA `6e32e6a771bf723542b6cbd741965cb53acf4741`. All 8 steps succeeded; decoded log length 69,477 characters; **532 passed / 0 failed**. New premature-finish and abandonment assertions passed. The current documentation commits are descendants of the tested code SHA; no runtime/test changes followed it.


## Session 147 — Durable outcomes and immediate causal transfer

Run #345 verifies current main HEAD `61d046b68252ec6619e4a430366b6c266646fcc4`: 8/8 job steps succeeded, decoded log 69,476 characters, `532 passed / 0 failed`. [CI run #345](https://github.com/airanpaku-commits/main/actions/runs/51716891367).

Session 147 source audit found that `abandon()` currently records the outcome only in Coordinator memory; `SessionRecordingSession.finish()` closes and returns the recorder without appending a terminal outcome. Durable `completed`, `abandoned`, and `failed` semantics remain a prerequisite for reliable participant datasets.

The research measure is refined toward immediate transfer: first B prediction/intervention before B-specific feedback, with eventual success measured separately and a matched no-A baseline used to control practice and task difficulty. See [Session 147 devlog](devlog/2026-12-25-session-147.md) and [Technical Design](experiments/exp-001/technical-design.md).

## Session 148 — Durable session outcomes

Schema-v4 participant traces now include a terminal `session_ended` event for `completed`, `abandoned`, or `failed`. Completion requires the holdout-transfer phase; terminal traces reject later events; JSON replay verifies the outcome. Legacy v1-v3 traces are not assigned fabricated terminal outcomes. Implementation and tests are committed, but the new test SHA has not yet been verified by CI. See [Session 148 Devlog](devlog/2026-12-25-session-148.md).



Session 148 CI found a generic-profile compatibility regression (Run #350: 539 passed / 5 failed). The completion phase restriction is now limited to the A-to-B profile, and producer event-count assertions include the terminal event. Corrected test SHA `ec62f99` has not yet been verified by CI. Details: [Session 148 Devlog](devlog/2026-12-25-session-148.md).



Session 148's second CI iteration (Run #353, SHA `ec62f99`) reported 532 passed / 3 failed. The remaining issues were test assumptions about terminal-event count and profile-scoped completion. Corrected in `1088ae8`; its CI result is not yet confirmed. See [Session 148 Devlog](devlog/2026-12-25-session-148.md).



Session 148 final CI: Run [#355](https://github.com/airanpaku-commits/main/actions/runs/51732076543) verifies exact code/test SHA `1088ae8`: all 8 steps succeeded, **547 passed / 0 failed**. This includes durable terminal outcome, JSON replay and generic-profile compatibility tests. Later changes are documentation-only.


## Session 149 — A-to-B scene integration re-audit (2026-12-25)

Run [#355](https://github.com/airanpaku-commits/main/actions/runs/51732076543) verifies exact Runtime/test SHA `1088ae8`: all 8 steps succeeded, decoded log 70,850 characters, **547 passed / 0 failed**. This verifies domain behavior including durable terminal outcomes, not end-to-end scene integration.

A fresh source audit confirms Main still launches SpatialRoom and HeldOutRoom independently; SpatialRoom does not use the Coordinator or ParticipantEventProducer; HeldOutRoom creates a new standalone recording; and project.godot has no persistent experiment-session autoload. The Coordinator is therefore still disconnected from the participant path. A-to-B is not yet playable as one continuous session. No Runtime/test change was made in Session 149; this is an explicit no-code-progress audit. See [Session 149 Devlog](devlog/2026-12-25-session-149.md).

Next: implement a dedicated A-to-B entry/consent route and persistent owner, then inject one Coordinator into SpatialRoom and HeldOutRoom. Define a versioned neutral mapping for A's semantic IDs before recording. Add room-level event/display parity and scene-transition JSON round-trip tests.


## Session 150 — Corrected room-recording boundary (2026-12-25)

A fresh source audit corrects the Session 149 wording: HeldOutRoom already has consent-gated standalone recording and a room-level integration test. It records accepted/rejected/cancelled drag resolutions and the qualitative observations shown through the participant presentation DTO; its test checks consent denial, topology visibility, pickup-time timestamp, evaluator/raw-physics exclusion and JSON round-trip. This is covered by Run #358 (547 passed / 0 failed).

The missing integration is narrower but still decisive: SpatialRoom has no injected shared recorder/producer; Main opens A and B independently; the Coordinator is not instantiated by either scene; and HeldOutRoom starts a separate standalone `holdout_transfer` / `generic_v1` trace rather than accepting the A-to-B lifecycle. No continuous A→commitment→B participant session exists yet. Next: persistent session owner, explicit versioned semantic-to-neutral ID mapping, A event capture, commitment-gated B injection, while preserving standalone Generic B mode. See [Session 150 Devlog](devlog/2026-12-25-session-150.md).

Run #358 tested exact SHA `8d6ca5c25ad24c1d9bc1fd6e08bbba4bf97ef1c9`: job `159947130409`, all 8 steps succeeded, decoded log 70,770 characters, **547 passed / 0 failed**. Current documentation HEAD after Session 150 is not covered by that run.


## Session 151 — Shared-session integration re-audit (2026-12-25)

Run [#359](https://github.com/airanpaku-commits/main/actions/runs/51748013500) verifies exact prior HEAD `2f42d45`: job `159974148610`, all 8 steps succeeded, decoded log 70,771 characters, Godot 4.4.1, **547 passed / 0 failed**. Coordinator and participant producer assertions are visible as PASS; expected malformed-JSON negative fixtures emit parser errors followed by passing recovery assertions. This does not establish end-to-end A-to-B playability.

Re-audit confirms Main opens SpatialRoom and HeldOutRoom independently; SpatialRoom owns its graph/controller locally and has no shared recorder/producer injection; Coordinator is not scene-owned; HeldOutRoom has a tested standalone Generic recorder but no injected A-to-B mode; project.godot has no autoload. No Runtime/test changes this session. Discussion access was unavailable; all-state issue and PR searches returned zero. See [Session 151 Devlog](devlog/2026-12-25-session-151.md). Next: design a versioned semantic-to-neutral mapping and persistent session owner, then inject one Coordinator into both rooms while preserving standalone Generic B mode.


## Session 152 — A/B identity boundary audit (2026-12-25)

Run [#360](https://github.com/airanpaku-commits/main/actions/runs/51754830921) verifies exact prior HEAD `dd5387575c71076179698216c2c7666913270325`: job `159995956485`, all 8 steps succeeded, decoded log 70,849 characters, **547 passed / 0 failed**. This is the latest workflow run and verifies the Session 151 documentation HEAD.

A source-level re-audit confirms the remaining gap: Main launches A and B independently; SpatialRoom has no shared recorder/producer; Coordinator is never instantiated by a scene; HeldOutRoom's consented recorder is standalone Generic. No Runtime/test changes this session.

Important mapping correction: SpatialRoom has four semantic components but five port vertices because the cable has two endpoints. Map component identity separately from port identity; do not create a fake fifth A object or map ports as objects. Keep B's participant-neutral vocabulary and evaluator projection boundary. See [Session 152 Devlog](devlog/2026-12-25-session-152.md). Next: versioned component/port mapping contract plus one persistent owner, then injected A/B lifecycle.


## Session 153 — A action identity audit (2026-12-25)

Run [#361](https://github.com/airanpaku-commits/main/actions/runs/51762576883) verifies exact SHA `62dc986`: 8/8 steps and **547 passed / 0 failed** (decoded log 70,776 characters). Session 153 made documentation-only changes; the new HEAD is not covered by that run.

A-to-B integration needs more than component ID translation. A's cable has two ports on one component, but the current participant action event stores object IDs only. A component-only record cannot distinguish the endpoint changed. Next: versioned, validated neutral endpoint identities (object + port), legacy trace compatibility tests, then a persistent session owner and injected A/B lifecycle. No Runtime progress or participant evidence this session. See [Session 153 Devlog](devlog/2026-12-25-session-153.md).


## Session 154 — Endpoint identity applies to existing B recording (2026-12-25)

Run [#362](https://github.com/airanpaku-commits/main/actions/runs/51770123765) tested exact SHA `65ae31a`: all 8 steps succeeded; decoded log 70,770 chars; **547 passed / 0 failed**. Later main checkpoint `15f4398` is not covered; its commit-scoped push lookup returned no run.

Correction to Session 153: endpoint information is lost not only in the future A integration. Existing HeldOutRoom standalone B recording calls `record_drag_resolution(source_component, target_component, ...)` and records object IDs only, although its input handler knows source and target port IDs. Thus two interventions on different ports of one component can collapse into the same participant action identity. SpatialRoom has no participant Producer yet. The current Producer payload has only intent/object_ids and no endpoint fields.

Decision: implement versioned neutral source/target endpoint pairs (object + port), validated against the participant-facing vocabulary. Do not serialize semantic component names or evaluator/physics fields. Preserve old traces without inventing missing port identities. Add endpoint distinction, invalid-pair, source/target ordering and JSON round-trip tests before wiring shared A/B lifecycle. See [Session 154 Devlog](devlog/2026-12-25-session-154.md).

No Runtime/test changes or local Godot execution in Session 154. Official Godot archive checked 2026-12-25: 4.8 stable (2026-12-10), 4.9-dev1 (2026-12-23); official policy lists 4.8 supported and 4.4 EOL. CI remains pinned to 4.4.1.


## Session 155 — Endpoint-level action identity (2026-12-25)

Run #363 verifies exact SHA `5ae3b3b`: all 8 job steps succeeded; decoded log 70,771 characters; **547 passed / 0 failed**. The new Session 155 runtime/test SHA `481b777` is covered by Run #367, which was queued when recorded; no result is claimed yet.

Added optional neutral `source_endpoint` and `target_endpoint` pairs to schema-v4 action attempts. The Producer validates object/port pairs against the participant-facing vocabulary; HeldOutRoom now passes the actual ports captured at drag pickup/release. Cancellation records its source port and no invented target. Legacy events without endpoint fields remain valid and endpoint-unknown. A-side mapping and shared A-to-B lifecycle remain outstanding. See [Session 155 Devlog](devlog/2026-12-25-session-155.md).


### Session 155 CI correction

Run #367 tested exact SHA `481b777` and failed: **550 passed / 3 failed**. The decoded log showed that the endpoint test inserted an event at elapsed time 4 before existing events at 2 and 3, correctly triggering the recorder's monotonic-time guard. The test was reordered; fix commit `c8b90eb` is covered by Run #369, queued at this update. No success is claimed yet.


### Session 155 second CI correction

Run #369 tested `c8b90eb` and reported **552 passed / 1 failed**. The only failure was a stale event-count expectation: the new endpoint attempt plus the terminal event makes the final count 6, not 5. Endpoint-specific validation and room assertions passed. Corrected the assertion in `9dd3df`; matching CI is not yet available, so no result is claimed.


### Session 155 final endpoint CI result

Run #371 verifies exact test SHA `9dd3df4`: all 8 job steps succeeded; decoded log 71,360 characters; **553 passed / 0 failed**. It explicitly confirms source/target port preservation, invalid pair rejection, and cancellation without an invented target. Earlier failures were test-fixture-only: #367/#368 (550/3, elapsed-time ordering), #369/#370 (552/1, stale final event count). Later documentation commits are not covered by #371.


## Session 157 — Persistent experiment session owner

Added an Autoload owner for the Coordinator/Producer so the same experiment recording can survive room-node replacement. Consent remains explicit; declined sessions expose no producer. Lifecycle forwarding and persistence tests were added. SpatialRoom and Main are not yet wired to this owner, so this is not yet a playable continuous A-to-B flow. Run #383 for exact runtime/test SHA `e915384` was still running when documented; no result is claimed. Baseline Run #377 is 566 passed / 0 failed on `c5aa6de` only. See [Session 157 Devlog](devlog/2026-12-25-session-157.md).


### Session 157 final CI result

Run [#383](https://github.com/airanpaku-commits/main/actions/runs/51799483061) verifies exact Runtime/test SHA `e915384`: all 8 steps succeeded, decoded Godot 4.4.1 log 74,135 characters, **579 passed / 0 failed**. New consent, persistent producer, room-node replacement and A-to-B lifecycle forwarding assertions passed. Later documentation commits are not covered. See [Session 157 Devlog](devlog/2026-12-25-session-157.md).


## Session 158 — Live A consent and participant capture

SpatialRoom now presents a visible Y/N recording decision before revealing the topology. On consent it starts the persistent `ExperimentSessionOwner`, receives the owner's single producer, and records live touch/mouse drag resolutions plus qualitative Strike observations through the neutral endpoint adapter. N permits unrecorded play. Backspace marks an active A session abandoned.

Run [#395](https://github.com/airanpaku-commits/main/actions/runs/51807915946) verifies exact Runtime/test SHA `488a6c3`: all 8 job steps succeeded; decoded Godot 4.4.1 log 75,409 characters; **592 passed / 0 failed**. Live touch drag, committed resolution, Escape cancellation, observation/display count and semantic-ID exclusion assertions pass. This is A-only recording integration, not a complete A-to-B experience. See [Session 158 Devlog](devlog/2026-12-26-session-158.md).

## Session 159 — A-to-B integration audit

The Session 159 source audit found that the current Main menu can open HeldOutRoom directly, bypassing A and any Commitment. HeldOutRoom still creates a separate recording session/producer; it does not consume the A ExperimentSessionOwner. The current Owner finish path returns an in-memory recorder but does not invoke SessionTraceStore, so durable persistence/export is not yet established. The schema already validates a three-part one-time Commitment and gates the forecast phase; the missing work is the player UI, same-owner B injection and durable separately consented export.

Run [#396](https://github.com/airanpaku-commits/main/actions/runs/51808077738) verifies exact HEAD ce638ae: 8/8 steps, 75,402-character decoded log, **592 passed / 0 failed**. This verifies the existing Session 158 code only. Session 159 made no Runtime changes. See [Session 159 Devlog](devlog/2026-12-26-session-159.md).


## Session 160 — owner-level separately consented persistence

ExperimentSessionOwner now retains the terminal recorder after completed, failed or abandoned outcomes and exposes a separate `save_completed_trace(export_consent)` API backed by SessionTraceStore, plus validated `load_saved_trace(session_id)`. Active-session export is rejected; declining export consent writes no trace. The new owner orchestration test uses the existing in-memory filesystem fake and checks exact event-array read-back. This does not add a player-facing export dialog or prove real filesystem integration for this new Owner path.

Run #397 verifies the pre-change baseline SHA `cacbd766`: 8/8 steps, 75,483-character decoded log, **592 passed / 0 failed**. Run [#400](https://github.com/airanpaku-commits/main/actions/runs/51822276242) verifies exact test SHA `3161f16`: 8/8 steps, 76,493-character decoded log, **604 passed / 0 failed**. The new Owner tests confirm export refusal while active, no write on declined consent, durable save on affirmative consent, and exact event-sequence read-back. Two JSON parse errors are intentional malformed-input fixtures; no script error occurred. See [Session 160 Devlog](devlog/2026-12-26-session-160.md).


Session 160 follow-up: added a second Owner integration test using the real LocalTraceFileSystem under user://. It runs the complete terminal lifecycle, saves after affirmative export consent, reloads and compares the exact ordered events and terminal outcome, then deletes its isolated fixture. Run [#403](https://github.com/airanpaku-commits/main/actions/runs/51822481163) verifies exact SHA `97c4f87`: 8/8 steps, 77,355-character decoded log, **614 passed / 0 failed**. Real user:// save, reload, exact event-array comparison, terminal outcome and fixture cleanup all PASS. Two expected malformed-JSON negative fixtures emit parser errors; no script error. See [Session 160 Devlog](devlog/2026-12-26-session-160.md).


Session 161: SpatialRoom's missing-owner fallback was fail-open. It now leaves the consent gate closed when the Autoload is unavailable; Y fails without unlocking the room, and N explicitly selects unrecorded demo mode. Runtime/test commit `d177963`; CI pending, so no new pass count is claimed. See [Session 161 Devlog](devlog/2026-12-26-session-161.md).


Session 161: Fixed SpatialRoom's fail-open fallback. If the session-owner Autoload is missing, the consent decision remains pending; only an explicit N selects unrecorded demo mode. Run [#406](https://github.com/airanpaku-commits/main/actions/runs/51829124897) verifies exact Runtime/test SHA `d177963`: 8/8 steps, decoded log 77,637 characters, **617 passed / 0 failed**. See [Session 161 Devlog](devlog/2026-12-26-session-161.md).


### Session 162 — distinguish demos from transfer evidence

Session 162 clarifies that standalone B and the Main vibration panel are independent demos, not a completed A-to-B transfer path. The research vertical slice remains outstanding. See [Session 162 Devlog](devlog/2026-12-26-session-162.md).


### Session 162 CI correction

Run [#409](https://github.com/airanpaku-commits/main/actions/runs/51836195060) tested the exact UI-label Runtime commit `fe578ab43dab96d45814dad447fb5b0b4cecc9fd`. All steps except `Run domain tests` succeeded; decoded job log length was 77,725 characters. Result: **616 passed / 1 failed**. The single failure was a stale Main-scene test expecting the old misleading text `転移実験 B`; the runtime label change itself loaded and the remaining 616 assertions passed. The two JSON parser errors were the known malformed-input fixtures. Corrected the assertion to require `B単独デモ` and the explicit A-Commitment non-inheritance wording in test commit `10771425f6a6de7599954b609275dfc74511484f`. At the time of this update, commit-scoped push-run lookup had not yet returned a run for `10771425`; its CI result is unverified. No pass claim is made for the corrected test SHA.


### Session 162 corrected CI result

Run [#411](https://github.com/airanpaku-commits/main/actions/runs/51836259931) verifies exact corrected Runtime/test SHA `10771425f6a6de7599954b609275dfc74511484f`. Job `160256354995`; all eight steps succeeded (Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job). Decoded Godot 4.4.1 log length: 77,557 characters. Final result: **617 passed / 0 failed**. The corrected Main-scene assertion explicitly checks the standalone B wording and states that A's Commitment is not inherited. The only `SCRIPT ERROR:` occurrences are the workflow's grep command text; no actual script-error diagnostic appears. The two JSON parser errors from deliberately malformed-input fixtures remain expected. Checkout Node.js 20 deprecation warning is non-fatal. This verifies the corrected Runtime/test commit `10771425`; later documentation-only commits are not covered. URL: https://github.com/airanpaku-commits/main/actions/runs/51836259931.


## Session 163 — A → Commitment → B scene continuity

Added a player-facing three-part Commitment screen. A valid Commitment is appended to the existing owner-backed session before B is revealed. HeldOutRoom now has an explicitly authorized injected-owner mode that reuses the same recorder and producer; a one-time token prevents the standalone B demo from accidentally inheriting an unrelated active session. Invalid Commitment leaves B locked. This is a connected scene path, not yet a blind transfer trial: B feedback is currently available before a forecast is committed. See [Session 163 Devlog](devlog/2026-12-26-session-163.md).

Run [#414](https://github.com/airanpaku-commits/main/actions/runs/51843568620) verifies exact Runtime SHA `1b608a7`: 8/8 steps, 78,720-character decoded log, **627 passed / 0 failed**. Run [#415](https://github.com/airanpaku-commits/main/actions/runs/51843700913) verifies authorization SHA `0ff3e25`: 8/8 steps, 78,753-character decoded log, **628 passed / 0 failed**. Run [#416](https://github.com/airanpaku-commits/main/actions/runs/51843796954) verifies exact latest Runtime SHA `29822b0`: 8/8 steps, 79,218-character decoded log, **632 passed / 0 failed**. Two malformed-JSON negative fixtures emit expected parser errors; no script error. Checkout Node.js 20 warning is non-fatal.


### Session 164 — blind forecast gate

The injected A-to-B route now requires five categorical forecasts before B topology or observations are shown. The recorder enforces exact target coverage, one-time commitment and forecast-before-transfer ordering under a new `a_to_b_transfer_v2` profile; legacy v1 behavior is preserved. Run [#420](https://github.com/airanpaku-commits/main/actions/runs/51850759257) verifies exact Runtime/test SHA `468e363d4c59a69fa8c7193d11ee7dc761e2c18e`: 8/8 steps, **657 passed / 0 failed**. This is a pre-feedback prediction gate, not yet evidence of human causal transfer. See [Session 164 Devlog](devlog/2026-12-26-session-164.md).


### Final documentation HEAD CI verification

Run [#421](https://github.com/airanpaku-commits/main/actions/runs/51850934094) verifies exact documentation HEAD `771b69b920ade5294e06e01257b980dfb71d5c2c`. Job `160303357794`; all eight steps succeeded; decoded Godot 4.4.1 log 81,506 characters; **657 passed / 0 failed**. The two JSON Parse errors are the known malformed-input negative fixtures. No actual GDScript script-error diagnostic appears. This closes CI verification for Session 164 documentation HEAD.


### Session 165 — accepted intervention and live topology identity

New A-to-B sessions use protocol profile `a_to_b_transfer_v3`: rejected attempts no longer consume the first accepted intervention, the first accepted B topology operation is tagged at resolution, and later accepted operations are tagged as adaptation. Legacy v2 attempt-time semantics remain replay-compatible. A's topology fingerprint now derives from the actual live participant projection rather than a separately authored contract constant.

Run [#439](https://github.com/airanpaku-commits/main/actions/runs/51857652214) verifies exact Runtime/test SHA `a6bec68b53d8b09f1b31f38de16039c1bafc3d4b`: 8/8 steps, 83,363-character decoded Godot 4.4.1 log, **676 passed / 0 failed**. See [Session 165 Devlog](devlog/2026-12-26-session-165.md) for the failure history, compatibility decision and remaining limitations.


## Session 166 — terminal evidence design

The terminal review is specified to preserve the original pre-feedback forecast, compare it only with observations actually displayed to the participant, keep missing observations explicit, and separate prediction agreement from rejected attempts, first accepted intervention, adaptation and later belief revision. Export consent remains separate from recording consent; success must be shown only after the existing trace store confirms save/read-back. This session made no runtime/test changes and claims no new CI result. See [Session 166 Devlog](devlog/2026-12-26-session-166.md) and [technical design](experiments/exp-001/technical-design.md).


## Session 167 — terminal review and export consent

Injected B now exposes an F-key completion path. The terminal review compares each frozen pre-feedback forecast with the first participant-visible observation for that target after B enters holdout_transfer. Later observations do not replace the first comparison; missing observations remain unobserved and are excluded from the exact-match denominator. Rejected attempts, first accepted intervention and later adaptations are shown separately. The review maps forecast weak to observation low only for the matching display label “弱い”; stored event values remain unchanged.

Export is a separate decision from recording consent. Decline does not invoke save. Accept saves, reloads and compares the complete ordered event list before showing confirmation. The new deterministic review-builder test is committed, but no CI result is yet available for its exact SHA. Run #440's 676/0 result applies only to older SHA f84f109, not Session 167. See [Session 167 Devlog](devlog/2026-12-26-session-167.md) and [Technical Design](experiments/exp-001/technical-design.md).


### Session 167 CI verification
Run [#443](https://github.com/airanpaku-commits/main/actions/runs/51870477646) verifies exact test SHA `2cf09e68de28ba1ef28458e956355da149fa7020`: 8/8 workflow steps succeeded, decoded Godot 4.4.1 log 83,865 characters, **682 passed / 0 failed**. Run [#444](https://github.com/airanpaku-commits/main/actions/runs/51870509925) verifies UI polish SHA `56001fa64be8f6af78f83fa585b9c86faa565f66`, also 8/8 and 682/0. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic. Later documentation commits are not covered. See [Session 167 Devlog](devlog/2026-12-26-session-167.md).


## Session 169 — Terminal export consent

Fixed a contradictory terminal export decision: decline now finalizes no-export and disables both controls; affirmative consent disables decline, remains in force across persistence failures, and permits retry; exact read-back success finalizes export and disables save. Added callback-level tests for F-key terminal activation, decline/no-write, transient write failure/retry, exact read-back success and post-decision callback rejection.

Runtime commit: 21835e47dc2de564b71c5129e2bc8e9fe55811b5. Test commit: be66434b854b47c8ad4564e70d2be4784c97b9d3. Run #448 targets the exact test SHA; job 160408644752 was queued at last check, so test results are pending.

### Session 169 verified CI
Run #448 (https://github.com/airanpaku-commits/main/actions/runs/51883644845) verifies exact test commit be66434b854b47c8ad4564e70d2be4784c97b9d3: all 8 job steps succeeded; decoded Godot 4.4.1 log 85,953 characters; 707 passed / 0 failed. The run includes explicit F-key terminal and export-consent callback assertions, decline/no-write, transient write failure/retry and verified-success finalization. Two malformed-JSON negative fixtures produce expected parser errors; no actual GDScript script-error diagnostic. Subsequent documentation commits are not covered by this run.


## Session 170 — Export read-back failure coverage (2026-12-26)

Added a callback-level regression test for the case where a trace write succeeds but the UI's subsequent final-file read-back fails. Affirmative consent remains granted, success is not displayed, retry remains enabled, decline remains disabled, and a later retry verifies the trace. Runtime code is unchanged. Test commit: `1760823a23c6b694cc7275074c0a7f7581da87f8`. Its push-triggered Actions run was not yet visible at the time of this update, so no result is claimed. Previous verified baseline [Run #448](https://github.com/airanpaku-commits/main/actions/runs/51883644845) reports 707 passed / 0 failed for a different SHA. See [Session 170 Devlog](devlog/2026-12-26-session-170.md).


### Session 170 verified test result
[Run #451](https://github.com/airanpaku-commits/main/actions/runs/51890094369) verifies test SHA `1760823a23c6b694cc7275074c0a7f7581da87f8` with all 8 steps successful and **719 passed / 0 failed**. The new callback test covers post-write read-back failure, consent retention, withholding success, retry and successful verification. Subsequent documentation HEAD `c39e1ad...` has no matching push run and is not claimed as CI-covered. See [Session 170 Devlog](devlog/2026-12-26-session-170.md).



## Session 171 — Evaluator sentinel boundary test (2026-12-26)

Added regression coverage for evaluator-only sentinel exclusion from participant event payloads, terminal review output and consented export. Runtime code is unchanged. Matching CI Run #454 is pending at the time of this documentation update; no new test count is claimed. See [Session 171 devlog](devlog/2026-12-26-session-171.md).


### Session 171 CI failure and correction

Run #454 (https://github.com/airanpaku-commits/main/actions/runs/51897051213) tested `54e36375ea94b478215fd61a408857d9e2d616d3`: 7/8 steps succeeded; the domain-test step failed with **733 passed / 1 failed**. The sole failure was a test-fixture vocabulary mismatch: observation producer accepts `none/low/medium/strong`, while the new test used forecast label `weak`. Corrected both the invalid-payload case and valid observation to `low` so the test isolates the unknown evaluator-field rejection. Fix commit: `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`. Its matching push workflow lookup had no run at the last poll; no result is claimed yet. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 verified CI result

[Run #456](https://github.com/airanpaku-commits/main/actions/runs/51897167371) checks SHA `4212b832362a6896d39237ec1206e59c42a6bda9`, three commits ahead of and descending from the corrected test commit `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`. Job `160451922791`; all 8 steps succeeded; decoded Godot 4.4.1 log 88,353 characters; **734 passed / 0 failed**. Explicit PASS lines verify evaluator sentinel rejection, terminal review exclusion, export exclusion, reload and exact event equality. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic; checkout Node.js 20 deprecation warning is non-fatal. The subsequent documentation HEAD is not claimed as covered by this run. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 direct test-SHA verification

[Run #457](https://github.com/airanpaku-commits/main/actions/runs/51897246349) verifies the exact corrected test SHA `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`: job `160452173431`, all 8 steps succeeded, decoded Godot 4.4.1 log 88,349 characters, **734 passed / 0 failed**. Explicit PASS lines cover sentinel rejection, terminal-review exclusion, export exclusion, reload and exact event equality. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic; checkout Node.js 20 deprecation warning is non-fatal. Run #458 was in progress on a later documentation SHA when recorded; the current root README HEAD is not claimed covered. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


## Session 172 — Full scene integration test (2026-12-26)

Added a SceneTree test for the actual Main → A consent → Commitment → injected B forecast → transfer → terminal review → export → real `user://` read-back and fixture deletion path. It uses actual scene transitions, input handlers and UI button signals, then compares the exact ordered event arrays through the same Autoload Owner. Test-only commit: `63dccd56c58778b37bb8688114ea9575e49c3fad`; no Runtime change. Run #460 (ID 51902790130) was queued at the time of this note; no test result is claimed. Previous Run #459 verifies SHA `83f5586...` only (734 passed / 0 failed). See [Session 172 Devlog](devlog/2026-12-26-session-172.md).

The integrated test does not yet combine a physical A topology edit and accepted B intervention in one traversal. Post-feedback belief revision remains unimplemented; human causal-transfer and enjoyment evidence is absent.


### Session 172 integration test correction

The first Main→A→Commitment→B→terminal→export/read-back traversal reached all assertions (750 passed / 0 failed), but Run #460 correctly failed the job because the C-key scene transition exposed a real `SpatialRoom._unhandled_input` viewport access after node detachment. Runtime fix `1ef18d6e3c27973d230674cbf94ec4be5f061808` now marks input handled before changing scenes. Run #462 for the exact fix SHA was still in progress when documented; no success is claimed. See [Session 172 Devlog](devlog/2026-12-26-session-172.md).


## Verified Runtime-fix CI result
- Run #462 (ID 51902869059) verifies exact Runtime SHA `1ef18d6e3c27973d230674cbf94ec4be5f061808`; job `160470176385`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 job log: 89,956 characters. Final summary: **750 passed / 0 failed**. The actual Main → A → Commitment → injected B → forecast → observation → F-key terminal → explicit export → real `user://` read-back → exact event equality → fixture deletion path passed. No actual GDScript `SCRIPT ERROR:` diagnostic remains.
- The two malformed-JSON negative-fixture Parse JSON errors are expected; checkout Node.js 20 deprecation warning is non-fatal.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51902869059.
- Run #462 verifies the Runtime fix and test already present at that SHA, not subsequent documentation commits.


### Session 173 — physical A/B interaction integration test

Extended the real Main→A→Commitment→B→terminal→export/read-back scene traversal to include an accepted A topology drag and observation before Commitment, plus an accepted physical B topology intervention after the frozen five-target forecast. The test asserts the B event is `first_accepted_intervention`. Test-only SHA: `61c858c4a50387e3ee14281c86527cc35d042d51`. Run #465 was in progress when documented; no result is claimed. Details: [Session 173 Devlog](devlog/2026-12-26-session-173.md).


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


### Session 174 — append-only post-feedback belief revision

Added schema v5 `belief_revised` events and an Owner API. Revisions cite the original Commitment and one or more participant-visible B observations after the frozen forecast; they append without changing original Commitment or Forecast. Multiple revisions, strict field allowlists, monotonic indexes, JSON replay and v4 compatibility are covered by tests. This is currently API-level; player-facing revision capture and a full scene test containing a revision remain outstanding.

Run #482 verifies exact test SHA `3d3797e1061bcc0d701d366b1fa97faea1d054ce`; all 8 steps succeeded; **775 passed / 0 failed**. Details and earlier CI failures: [Session 174 Devlog](devlog/2026-12-26-session-174.md). CI URL: https://github.com/airanpaku-commits/main/actions/runs/51915544910.


## Session 175 — Player-facing belief revision

Players can now optionally revise their causal model after B feedback. The UI preserves the original Commitment, lets players select participant-visible B observations as evidence, and appends a schema-v5 `belief_revised` event before terminal closure. Run #485 verifies the exact scene-test commit: all 8 workflow steps succeeded; **785 passed / 0 failed**. The test covers A/B interaction, evidence selection, revision append, immutable original Commitment/Forecast, export, real `user://` read-back and cleanup. See [Session 175 Devlog](devlog/2026-12-26-session-175.md) and [CI Run #485](https://github.com/airanpaku-commits/main/actions/runs/51921619196).


## Session 176 — revision validation

Additional scene-level regression checks cover missing evidence, incomplete revised-model input, and skipping revision without appending an event. The skipped trace is also reloaded and compared against the exact in-memory event sequence. Test commit: `54e12d50094caafbc3f611c9215445d1b48624b0`. Run #487 verifies test SHA `54e12d50094caafbc3f611c9215445d1b48624b0`; all 8 steps succeeded; **793 passed / 0 failed**. Details: [Session 176 Devlog](devlog/2026-12-26-session-176.md) and [CI Run #487](https://github.com/airanpaku-commits/main/actions/runs/51927798636).

Run #488 verified prototype README descendant `7ebaf8dc4116a115eeb9f76040cec774beb3e74d`; all 8 steps succeeded; **793 passed / 0 failed**. [CI Run #488](https://github.com/airanpaku-commits/main/actions/runs/51927858618). The current root README HEAD is not yet verified by an exact push run.


## Session 177 — Frozen Forecast in revision UI

The optional post-feedback revision screen now displays the immutable original Commitment alongside a read-only summary of all five categories from the canonical `forecast_committed` event. The full scene regression checks exact target/category correspondence and continues to verify that original Commitment and Forecast payloads remain unchanged after revision. Test SHA `4a5df866c7dc811e1e5f4a57e261fe020a84f1e3`; Run #492: all 8 steps succeeded; Godot 4.4.1; **800 passed / 0 failed**. https://github.com/airanpaku-commits/main/actions/runs/51934448188. See [Session 177 Devlog](devlog/2026-12-26-session-177.md). The runtime-only Run #491 was still in progress when documented.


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


### Session 179 — revision UI navigation and layout
The optional belief-revision screen now has explicit cyclic keyboard focus links across evidence choices, revision fields, submit and skip. Its panel is centered and constrained to the current viewport (maximum 850x490), with a scroll region sized to the available space and recalculation on viewport resize.

Automated checks verify next/previous focus NodePaths, representative viewport geometry (320x240 through 1920x1080, plus zero-size), and the live panel's applied geometry. Run #504 tested exact SHA `c842f09e5a4d6e66f80223cd8c5b2a8f95190e72`: both Godot 4.4.1 and 4.8.0 jobs completed all 8 steps and reported 851 passed / 0 failed. https://github.com/airanpaku-commits/main/actions/runs/51947512537

Runs #502 and #503 failed from a stale `panel` identifier left by the refactor; the focused fix passed in #504. Headless tests do not establish real Tab/Shift+Tab behavior, screen-reader semantics, absence of all visual clipping, platform parity or accessibility compliance. Manual usability review and a consented human pilot remain outstanding.


### Session 179 CI follow-up
Run #505 tested Prototype README descendant SHA `6d4ed72799325d8bda6c99c9f45a6261c1ffd0b8`. Both Godot 4.4.1 and 4.8.0 jobs completed all 8 steps and reported 851 passed / 0 failed. Decoded logs were 99,788 and 99,076 characters respectively. Two malformed-JSON negative-fixture parser errors and the Node.js 20 deprecation warning were non-fatal. The final Root README HEAD is later than the tested SHA and is not claimed CI-covered.


### Session 180
Fixed a responsive-layout contradiction in the belief-revision UI: the ScrollContainer no longer overrides the constrained panel with a desktop-sized minimum. The full scene test now resizes the live viewport to 320x240 and verifies the scroll area follows it. Run #507 tested exact SHA a5534cbf3cebb866af6a981ab66d4967dce5cde4 with 853 passed / 0 failed on both Godot 4.4.1 and 4.8.0. This is headless geometry evidence, not proof of visual clipping-free layout or accessibility. Details: devlog/2026-12-26-session-180.md.


## Session 181 — keyboard focus dispatch
The full revision flow now exercises synthetic Tab and Shift+Tab dispatch and checks the actual GUI focus owner, rather than only validating focus NodePaths. Run #509 verifies test SHA e72f71b9ec159c044b3fc2f2a626c16d648676ca: Godot 4.4.1 and 4.8.0 each completed all 8 CI steps and reported 856 passed / 0 failed. This is headless dispatch evidence, not proof of OS-level accessibility or screen-reader support. See [Session 181 Devlog](devlog/2026-12-26-session-181.md) and [CI Run #509](https://github.com/airanpaku-commits/main/actions/runs/51960901384).


### Documentation follow-up — Run #510
Run #510 (ID 51961021102) verifies Prototype README SHA bbfe22a1aef034f54dbb71fe1fc5b333b26e3d48. Both matrix jobs completed all 8 steps. Godot 4.8.0 job 160654075275 decoded log 99,505 characters; Godot 4.4.1 job 160654075489 decoded log 100,221 characters; both report 856 passed / 0 failed. No actual GDScript script-error or failed-script-load diagnostic. Two malformed-JSON negative-fixture parser errors are expected; checkout Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51961021102. This run verifies the Prototype README SHA, not later Root README updates.


## Session 182 — repeated live viewport validation

The optional belief-revision screen is now tested through sequential live viewport changes at 320x240, 640x480, 1024x768 and 1920x1080, including panel/scroll geometry containment and restoration. Run #512 verifies test SHA 9d18774af1691cada9dd638df68b72f036699410 on Godot 4.4.1 and 4.8.0: both jobs completed all 8 steps and report 871 passed / 0 failed. Headless bounds checks do not establish visual readability, platform parity, accessibility compliance, or human usability. See [Session 182 Devlog](devlog/2026-12-27-session-182.md).
