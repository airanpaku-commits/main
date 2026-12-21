# Phase-transition design for Experiment 001

**Status:** schema-v3 recorder transition implemented; UI phase split remains unimplemented  
**Date:** 2026-12-21

## Question

Can the current recorder support the experiment's intended sequence: spontaneous discovery first, then prompted forecast measurement, then hold-out transfer, without changing the meaning of earlier observations?

## Verified implementation facts

- `SessionEventRecorder` receives one phase in its constructor and stamps that same phase onto every event.
- `forecast_committed` is rejected when the recorder phase is `unprompted_exploration`.
- `SessionRecordingSession` exposes start, record_event, finish and is_recording; it has no phase-transition operation.
- The live `main.gd` always displays three forecast selectors and requires complete forecasts before a vibration strike. It records forecasts in scene-local `vibration_trace`, not through the session recorder.
- The event-trace contract says unprompted exploration should be silent and forecast-first prompting should occur only in a later phase.

These facts reveal a protocol/implementation mismatch. Simply connecting the current screen to the recorder would label prompted forecast behavior as the session's initial phase, or force the whole session into `forecast_trial`; neither captures first-contact discovery as specified.

## Hypothesis

A phase boundary must be explicit, ordered and recorded in the same participant trace. Earlier events must retain the phase in which they occurred. A phase change must not rewrite previous events or permit backward transitions.

## Alternatives

1. **Use forecast_trial for the entire recording.** Rejected as the default because it discards the distinction between unprompted discovery and prompted measurement.
2. **Create separate recorder sessions for each phase.** Possible, but it fragments one participant's timeline and requires a stable parent/continuation identifier, merge rules, and careful handling of interrupted sessions.
3. **Add a phase_changed event to one recorder.** Preferred for further design. The event is appended under the phase being exited, carries explicit from/to values, and only after successful append does the recorder switch its active phase. Allowed transitions should be forward-only: unprompted_exploration → forecast_trial → holdout_transfer. No implicit transition or backtracking.

## Proposed invariants

- Each event retains the phase active when it was appended.
- A phase transition is an explicit event with exact from/to values and monotonic elapsed time.
- Only the two forward transitions above are valid.
- A failed transition leaves the active phase unchanged and consumes no sequence number.
- Forecasts are forbidden until forecast_trial has begun.
- Hold-out outcomes must reference forecasts from the same hold-out trial context; cross-phase references are rejected unless a future protocol explicitly defines them.
- The UI must not show forecast prompts during unprompted exploration. The phase boundary is visible and deliberate, not triggered automatically by time or an arbitrary action count.
- Recording consent remains separate from local persistence consent.
- No AI, evaluator ground truth, hidden topology or scoring data enters participant-visible events.

## UI consequence

The current UI cannot be connected unchanged. Its forecast selectors are always visible, and the strike action always requires all forecasts. The next implementation should first expose a genuine unprompted mode without forecast selectors, while preserving the existing forecast trial as a later phase. If the existing generic sandbox cannot support meaningful unprompted interaction, the experiment should be redesigned rather than relabeling prompted behavior as spontaneous discovery.

## Test plan before implementation

1. Initial phase is unprompted_exploration.
2. Forecast append is rejected before the transition.
3. Valid transition is recorded in the phase being exited.
4. Following events carry forecast_trial.
5. Backward, skipped and repeated transitions are rejected without sequence consumption.
6. A failed transition does not mutate phase or trace.
7. JSON round-trip preserves each event's historical phase and transition order.
8. Forecast/outcome linkage remains valid within its phase.
9. Main-scene test verifies forecast controls are absent in unprompted mode and present only after explicit transition.
10. Declining recording consent leaves normal exploration playable and creates no recorder.

## Decision

Do not implement a thin recorder hookup yet. Resolve the phase model and make the UI capable of a genuinely unprompted first phase first. This is a higher-value correction than merely adding more logging because it protects the validity of the central discovery claim.

## Limitations and unresolved questions

- No human study has established that the current sandbox supports spontaneous causal discovery.
- It remains unclear what meaningful exploration actions should be available before the forecast task.
- The hold-out topology and transfer criterion still need pre-registration.
- This document is a design decision, not an implemented feature or test result.

## Sources

- [Session event trace contract](session-event-trace-contract.md)
- [Nature (2026-07-15), People use fast and flat simulation to reason about new games](https://www.nature.com/articles/s41586-026-10722-1) — supports the importance of how people reason about unfamiliar games; does not validate this prototype.
- [Microsoft Azure Architecture Center, Event Sourcing](https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing) — ordered append-only event principles; we do not adopt full event sourcing.


## Session 60 implementation refinement

Inspection of the current schema-v2 implementation found an additional migration constraint: the serialized envelope stores one `phase`, and `load_json` rejects any event whose `phase` differs from that envelope. Therefore a phase setter or `phase_changed` event added without changing serialization/replay would make a mixed-phase trace impossible to restore. The next implementation must use a new schema version, preserve the event-local phase, replay only the two allowed forward transitions, and validate the final active phase against the envelope. Existing v1/v2 traces must continue to load without rewriting their historical event labels. No implementation or tests were added in Session 60.


## Session 61 implementation result

The recorder now uses schema v3. Each event retains its historical phase. A `phase_changed` event is appended under the phase being exited, and the active phase advances only after the append validates. The only transitions are unprompted_exploration → forecast_trial → holdout_transfer.

The loader accepts schema v1, v2 and v3. V1 probability forecasts are migrated as before; v1/v2 records are re-emitted as v3. For v3, loading replays events from the first event's phase, validates every event's phase against replay state, and checks the envelope's final phase before mutating the destination recorder. Forecast outcomes are restricted to the phase in which the corresponding forecast was committed.

The consent coordinator exposes the transition only while recording consent is active. Tests now cover pre-transition forecast rejection, event phase attribution, forward-only transitions, atomic rejection/no sequence consumption, phase-scoped outcome validation, v1/v2 compatibility, v3 mixed-phase round-trip, invalid final-envelope atomicity, and consent gating.

This implements the recorder contract only. The live UI still exposes forecast selectors immediately; the unprompted exploration mode and explicit player-facing phase boundary remain outstanding. No claim of spontaneous discovery or human benefit is made.

CI for the code/test commits was queued during this documentation update; exact outcome and test count are to be added only after decoded job logs are available.

## Session 62 — First player-facing phase split

The live vibration panel now starts in `unprompted_exploration`: forecast title and selectors are hidden, and strikes are permitted without forecasts. Such strikes show observations only and store an empty predictions object, so no default selection is treated as player intent. The player explicitly advances to `forecast_trial`; only then are forecast controls revealed, and a strike requires complete forecasts before comparison. The phase label is stored in the scene-local experiment trace.

This phase state is currently UI-local and is not connected to the consented `SessionRecordingSession`; no persistence is implied. Holdout Transfer remains absent from the UI. The sandbox still has authored nodes, physical parameters, source and a limited topology intervention. This is a protocol correction and playable step, not evidence of spontaneous causal discovery or a novel experience. See [Session 62 devlog](../../devlog/2026-12-21-session-62.md). CI for the UI/test changes was pending at the time of the devlog; no test count is claimed here until decoded logs confirm it.


### Session 62 CI verification

Run #159 failed because the new visibility test used nonexistent `HBoxContainer.is_hidden()`; the job correctly failed on the Godot script error even though the test summary itself showed 298/0. The assertion was corrected to inspect the `visible` property. [Run #160](https://github.com/airanpaku-commits/main/actions/runs/50780743938) verifies commit `40e6ed2`: Godot 4.4.1, **312 passed / 0 failed**, all workflow steps successful. This verifies the scene-level unprompted-first and forecast-boundary tests. Later documentation-only commits are not covered by Run #160.
