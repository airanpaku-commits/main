# B trial coordinator contract — Session 87

Status: design contract only. No coordinator implementation, B UI integration, participant session, or human result is claimed.

## Purpose and boundary

The B room is currently a playable graph-intervention scene, not a valid measured transfer trial. A coordinator must orchestrate the trial without making the room aware of the expected answer.

Use three separate responsibilities:

1. **Participant room** — exposes visible objects, legal interactions, graph revision, and observations. It knows no evaluator target designation.
2. **Trial coordinator** — controls consent, phase order, prediction completeness, action/event chronology, and session completion. It receives only participant-safe identifiers and public room events.
3. **Evaluator** — retains the held-out target key and scores the completed trace after the participant-facing trial. It is not passed to the room, controller, recorder, or coordinator. This is an application boundary, not a security sandbox: same-process code can still share globals or captured state, so tests must inspect actual runtime payloads and exports.

The existing `MatchedTrialRunner.run_blind` Callable pattern is not sufficient isolation because a Callable can capture external state.

## B trial state machine

| State | Allowed operation | Forbidden operation |
|---|---|---|
| `not_started` | Play without capture; explicitly accept or decline recording | Implicit recorder creation |
| `forecast_trial` | Start a consented recorder; commit one complete forecast over visible response targets | Any topology mutation or strike before forecast commit |
| `holdout_transfer` | Record attempts/resolutions, mutate topology, strike and expose observations, reveal the earlier forecast outcome | Editing the committed forecast; evaluator target lookup |
| `finished` | Offer local persistence and export as separate opt-in actions | Further event capture or automatic file writes |

The B-specific recorder starts in `forecast_trial`, not `unprompted_exploration`: B's forecast must be committed before its first intervention. The Session 86 recorder correction permits `outcome_revealed` in `holdout_transfer` to reference the earlier `forecast_committed` event in `forecast_trial`, preserving actual event phase and append-only replay.

A declined recording choice must not prevent ordinary play. It must create no recorder, trace, persistence attempt, or export artifact.

## Event contract

- `session_started`: build identifier, initial public graph revision, and a non-identifying topology fingerprint only.
- `forecast_committed`: complete forecasts keyed by neutral participant-visible target IDs. Capture the returned event sequence for later reveal.
- `phase_changed`: transition from `forecast_trial` to `holdout_transfer` before enabling graph mutation.
- `action_attempted`: intent plus participant-visible object IDs, recorded before invoking the room/controller.
- `action_resolved`: reference the attempt sequence; include accepted/rejected and resulting public graph revision. A rejected action is still an attempt and must not be silently dropped.
- `observation_exposed`: observation ID and participant-visible content after the strike.
- `outcome_revealed`: reference the earlier forecast sequence and provide actual observations for exactly the forecasted visible targets. The event phase is `holdout_transfer`.
- `finish`: close capture before showing save/export controls.

Never serialize raw fixture dictionaries, graph internals, source/target/decoy evaluator labels, expected route, or a hidden answer. Participant IDs should be neutral stable tokens such as `object_01`, with a separately maintained display mapping that contains no target designation. Do not assume neutral IDs alone create a security boundary.

## Consent and data handling

- Recording consent is explicit and default-deny.
- A declined consent leaves the trial playable with no recorder.
- Local persistence calls `SessionTraceStore.save_trace` only after a separate affirmative choice.
- Export calls `SessionTraceStore.export_trace` only after a separate affirmative choice.
- No auto-save, background upload, remote telemetry, paid API, or external service.
- A completed in-memory trace may be discarded without persistence.
- Session IDs must be non-identifying and validated by the existing trace store.

## Required synthetic tests before UI integration

1. Declined consent: no active recorder; all capture methods reject; room remains playable.
2. Consent accepted: recorder starts in `forecast_trial` with only public metadata.
3. Incomplete or invalid forecast: no event appended and no phase transition.
4. Any attempted topology mutation before complete forecast: rejected before the room is called; graph snapshot/revision unchanged.
5. Complete forecast: exactly one forecast event; duplicate commit rejected.
6. Transition: one forward phase event; room mutation becomes enabled only afterward.
7. Accepted and rejected interactions: attempt precedes resolution; rejected action preserves graph and still records its rejection category.
8. Strike: observation event follows the relevant action resolution and contains no hidden fixture fields.
9. Outcome: later-phase reveal references the earlier forecast, exact visible target set, one-time only; schema-v3 JSON round-trip preserves phases.
10. Finish: further capture is rejected.
11. Persistence and export: each denied by default; one consent does not imply the other.
12. Export inspection: parse actual JSON and assert absence of evaluator IDs, hidden target key, expected path, file-system path and personal identifiers.
13. Boundary test: room/controller public API and coordinator constructor receive no evaluator object or fixture dictionary; evaluator scoring runs only after completion on a separate trace copy.

Do not treat a test that only checks method signatures as proof of information separation. Include a negative test that injects a sentinel evaluator-only string into fixture metadata and proves it cannot appear in participant events or exported JSON.

## Integration sequence

1. Refactor B fixture construction to return a participant room definition and evaluator key as distinct values. The room receives only the former.
2. Add a small typed coordinator that depends on the room's public interaction/observation interface, `SessionRecordingSession`, and `PredictionTrial`; it must not depend on `HeldOutTransferFixture`.
3. Add a neutral participant-ID mapping at the room boundary. Do not derive participant IDs from semantic component names.
4. Gate mutation and strike on the coordinator state.
5. Add synthetic end-to-end tests and inspect serialized export bytes.
6. Run a non-recorded usability dry run; verify discoverability, rejection feedback, touch behavior and task ambiguity.
7. Only after all gates pass, consider recruiting a small formative pilot with separate consent and a documented debrief.

## Explicit non-goals

- No AI agent, paid model API, generative rule engine, remote service, or telemetry.
- No claim that the vibration model represents calibrated physical wave propagation.
- No claim of novelty, unaided transfer, causal understanding, agency, or enjoyment before human evidence.
- No participant recruitment in this session.


## Session 89 source-audit correction

The separation above is still a target contract, not the current implementation. The current HeldOutRoom calls HeldOutTransferFixture.build() and consumes a combined result containing graph/physical values and semantic source_vertex, target_component, target_port, and decoy_vertex fields. It also hardcodes source_block/contact as the strike source and uses semantic component IDs in rendering and input helpers. Therefore the coordinator must not yet be integrated.

Before coordinator work, implement a builder API with two distinct outputs: (a) a participant-room definition containing graph/physical data, neutral stable object/port IDs, public strike-source ID and display labels; (b) an evaluator key containing source/target/decoy roles and expected relation. Pass only (a) into the room. Keep (b) outside the room/controller/recorder/coordinator call graph. This is not a same-process security sandbox.

Add an end-to-end negative test that injects a unique evaluator-only sentinel into evaluator metadata, constructs and runs the participant room using only (a), records representative participant events, exports via the actual trace store, parses the exported JSON and proves the sentinel/key are absent. The existing generic export sentinel test is insufficient because it does not traverse the B fixture/room path.

Session 89 made no runtime changes and added no tests. Run #231 remains the last directly rechecked Actions evidence: all eight steps succeeded, Godot 4.4.1, 405 passed / 0 failed on SHA 6f8e8ee2c4fcca640c635c9ebb3258326d4b25df; it does not verify current HEAD. See devlog/2026-12-23-session-89.md.


## Public-repository constraint — Session 91

The repository is public. Evaluator ground truth committed in this repository or bundled into the participant client is not secret, even if placed in a separate class/resource or represented by opaque IDs. The room/coordinator API split prevents accidental application-level access; it does not prevent source inspection.

For a blind human trial, keep evaluator mappings outside both the public repository and participant distribution, and score completed exported traces with a separately controlled offline evaluator. Public fixtures and expected results remain useful for regression tests but must be labelled public/non-blind. If separate custody cannot be maintained, do not call the task a blind benchmark.

This is a deployment constraint added after the Session 89/90 source audits; the runtime split and end-to-end sentinel test are still outstanding. See [Session 91 devlog](../../devlog/2026-12-23-session-91.md).


## Session 96 — End-to-end boundary audit (2026-12-23)

### Question
Does the public participant definition, B room, recorder and exporter together enforce an evaluator-safe participant trace?

### Verified current repository and Actions state
- Default branch is main; repository visibility is public. Current HEAD is 04d1e811ba32edab88855090535f79ee50825c72 (Session 95 devlog).
- Commit-scoped Actions lookups for current HEAD returned no push or schedule runs. Current HEAD has no verified CI result in this inspection.
- Re-fetched [Run #236](https://github.com/airanpaku-commits/main/actions/runs/51175366316), job test ID 158055634903, for code/test SHA f7ca64c357784f06db50ed29f9c9fa718cee6fb6. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length 56,737 characters; Godot 4.4.1; final summary **410 passed / 0 failed**. The log contains the text SCRIPT ERROR only in the workflow shell guard's grep expression; no actual SCRIPT ERROR: diagnostic was found in the captured job log. This run does not verify current HEAD.
- GitHub repository scan: open issues 0, closed issues 0, all-state PRs 0. No targets exist for fetching new conversation comments, reviews or inline comments. Discussions capability/access remains unverified because repository metadata does not expose it and no Discussions listing action was available. No replies or reactions.

### Source facts verified at current HEAD
- HeldOutTransferFixture.build_participant_definition() calls the combined public build(), then returns the same graph object, physical-node dictionary and semantic source_vertex. It is explicitly API-field minimization, not a separate anonymous participant graph.
- HeldOutRoom consumes that definition, but its source still contains semantic component/port IDs in PORT_POSITIONS, semantic labels in LABELS, and uses the fixture's semantic source vertex when striking. The rendered observation text is derived from those semantic labels.
- SessionEventRecorder._validate_payload() rejects unknown payload keys. For observation_exposed, it checks that observation_id is a String and that content exists; it does not constrain the type, vocabulary, length, or participant visibility of content. Other free-text fields are similarly producer-controlled.
- SessionTraceStore.export_trace() serializes the recorder and validates structural round-trip equality. It does not sanitize semantic content or know evaluator-only values.
- The existing export sentinel assertion uses a manually constructed recorder trace and checks that evaluator_secret is absent. It does not pass a sentinel through B fixture construction, actual room interactions, a consented recording lifecycle, and the actual exported JSON. It is not an end-to-end B leakage test.
- The B room's current strike() and cable reattachment methods are not connected to SessionRecordingSession; consent/forecast gating and real action/observation capture remain outside this scene.

### Hypothesis and alternatives
Hypothesis: the smallest useful next boundary is a participant-facing event producer that accepts typed, already-visible observation records and opaque participant IDs, rather than letting room code pass arbitrary strings and fixture-derived identifiers into the recorder.

Alternatives:
1. Tighten recorder schema alone — rejected as insufficient: a structurally valid string can still carry evaluator cues, and the recorder cannot infer what the participant actually saw.
2. Search/replace semantic IDs — rejected: source and public fixture remain inspectable, and labels can leak roles.
3. Introduce the coordinator immediately — rejected: the live room does not yet emit a trustworthy participant event stream.
4. First define a room event interface and producer-side allowlist; then integrate consent/forecast lifecycle and inspect actual exported JSON — selected.

### Changes and test results
- No runtime code changed and no tests were added or run in this session. This is a source and CI audit, not an implementation session.
- No test count is claimed for current HEAD. The 410/0 result belongs only to the earlier code/test SHA named above.
- No CI failure required a fix. The previous failure history remains unchanged.

### Limitations and unresolved questions
- The public repository and client cannot contain a secret blind evaluator key. Real ground truth for any blind pilot must be separately controlled outside this repository and participant package.
- An allowlist can prevent accidental field/content leakage only if the producer is the sole path into the recorder; direct recorder access remains a bypass unless ownership is constrained.
- A same-process GDScript boundary is not a security sandbox against source inspection, globals or captured references.
- The room is still mouse-oriented; touch behavior, target sizing and discoverability have not been tested.
- No participant data, unaided transfer, causal understanding, agency, novelty or enjoyment evidence exists. Recruitment remains closed.

### Next step
Implement a small typed participant-event producer with explicit event variants: action attempt, action resolution and observation shown. It should accept only neutral room object IDs and the exact display text/value actually shown; no fixture Dictionary, evaluator object, target/decoy role, or arbitrary metadata. Connect B room actions to this producer behind the existing explicit-consent session lifecycle. Add an end-to-end test that injects a unique evaluator sentinel into evaluator-only fixture metadata, performs both decoy and target interactions through the actual room path, exports and parses the JSON, then proves (a) the sentinel and semantic role keys are absent, (b) event order and revisions are preserved, and (c) denied consent produces no trace. Keep real blind ground truth outside the public repository.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.
