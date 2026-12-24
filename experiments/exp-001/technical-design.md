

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
