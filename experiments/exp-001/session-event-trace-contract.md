# Session event trace contract — Experiment 001 (2026-12-20)

## Decision and scope

Build a passive, append-only session trace before adding forecast UI or AI. The recorder observes what the player does; it must not prompt, coach, score, or alter simulation state. It is an experiment instrument, not an event-sourced rewrite of the game.

The purpose is construct validity: determine whether players spontaneously discover affordances and author goals before the experiment teaches them what to predict.

## Evidence and sources

- Collins et al. (2026-07-15), *Nature*, report that people use bounded, shallow simulation when reasoning about unfamiliar games. This supports preserving first-contact behavior before introducing a forecast task; it does not establish what this prototype's players will do. https://www.nature.com/articles/s41586-026-10722-1
- Lee, Heo & Lee (2024-02-27), *Cell Reports*, report that task design can affect causal-learning performance and efficiency in a 126-participant study. The protocol should therefore distinguish unprompted exploration from prompted measurement. https://pubmed.ncbi.nlm.nih.gov/38295800/
- A 2022 mixed-method study of experience-sampling reactivity reports changes in some measured variables and habituation effects under repeated questionnaires. This is not a game study, but cautions against frequent in-session prompts. https://pubmed.ncbi.nlm.nih.gov/36174163/
- Microsoft Azure Architecture Center's Event Sourcing guidance describes ordered append-only events and replay, while warning that event sourcing adds material complexity and is not appropriate for every system. We adopt only the small trace properties needed for this experiment, not full event sourcing. https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing

## Event envelope (schema version 1)

Every event has:
- `schema_version`: integer, initially 1.
- `session_id`: opaque per-session identifier; no account identity.
- `sequence`: strictly increasing integer assigned by the recorder.
- `elapsed_ms`: monotonic elapsed time since session start; wall-clock time is optional metadata, never ordering authority.
- `phase`: `unprompted_exploration`, `forecast_trial`, or `holdout_transfer`.
- `event_type`: one of the event types below.
- `payload`: event-specific, validated data.

Required event types:
1. `session_started`: experiment build, initial world revision, initial topology fingerprint.
2. `action_attempted`: raw player intent/input and referenced object/port IDs, captured before validation. This preserves failed attempts as behavior.
3. `action_resolved`: accepted/rejected outcome, rejection category, resulting world revision; no model chain-of-thought.
4. `observation_exposed`: only information actually made visible to the player, with stable observation IDs.
5. `hypothesis_authored`: optional participant-authored causal statement, recorded only when volunteered or requested at a phase boundary.
6. `goal_authored`: optional participant-authored goal and relevant object/receiver references.
7. `forecast_committed`: immutable receiver-level probability forecast, captured before outcome disclosure, with forecast target IDs and confidence/probability values.
8. `outcome_revealed`: actual observed outcomes and the forecast IDs they resolve.

## Ordering and integrity invariants

- Sequence is allocated by the recorder, not supplied by UI code; it is contiguous within a session.
- Events are append-only. Corrections are new annotation events referencing the original event ID; never rewrite prior events.
- A `forecast_committed` event must precede its linked `outcome_revealed` event. Reject late forecasts rather than silently reordering.
- `action_attempted` is distinct from `action_resolved`; failed/invalid attempts remain visible in the trace.
- Recorder calls cannot mutate WorldState, TopologyGraph, VibrationModel, RNG state, or player-visible output.
- Evaluator-only fields (ground truth, hidden topology, treatment arm, scoring) are stored in a separate evaluator record keyed by opaque event IDs. They must never enter player-visible snapshots or resolver inputs.
- Replay uses the same initial snapshot and ordered accepted action events. Rejected attempts and observations are replay annotations, not state mutations.
- Unknown event types/schema versions fail closed for scoring but preserve the raw trace for migration tooling.

## Privacy and measurement reactivity

- No name, email, account ID, voice, free-form chat transcript, or external telemetry.
- Store only actions, explicit player-authored hypothesis/goal text, exposed observations and forecast/outcome data needed for the stated research question.
- Do not ask for explanations after every action. Keep unprompted exploration silent; offer optional reflection only at a phase boundary.
- Make session recording visible in consent materials; provide a local export and deletion path before any human study.
- Do not infer intent from cursor movement or dwell time in v1. Such signals are noisy and can be intrusive.

## Alternatives considered

- Full event-sourced game state: rejected for now; costly and unnecessary because the current prototype is single-player and deterministic state changes already have domain history.
- Ad-hoc debug logging: rejected because it does not guarantee typed event identity, sequence ordering, or forecast-before-outcome.
- Frequent think-aloud prompts: rejected for the first phase because prompting can alter the behavior under study.
- Forecast-first quiz: retained only as phase 2, after spontaneous exploration.

## Implementation/test plan

Implement a pure GDScript `SessionEventRecorder` with no scene/UI dependency. Minimum tests:
1. sequence starts at zero and increments exactly once per accepted append;
2. malformed envelope/payload and unknown required fields are rejected without consuming sequence;
3. caller mutation after append cannot mutate stored payload (deep copy);
4. retrieval returns a deep copy;
5. action attempt and resolution remain distinct, including rejection;
6. forecast cannot be appended after its outcome;
7. outcome must reference an existing earlier forecast and matching target IDs;
8. recorder does not change a supplied world snapshot/revision;
9. serialization round-trip preserves event order and payload;
10. replaying accepted actions from baseline reproduces the same final state and revision.

Only after these pass should the recorder be attached to the scene. First human study remains blocked until consent, deletion/export and a minimal player-facing flow are ready.

## Success criteria and limitations

Engineering success means trace integrity and deterministic reconstruction only. It does not mean players discovered anything, transferred knowledge, felt agency, or enjoyed the experience. Those require a separate, consented human study with qualitative observation and predeclared measures.

Unresolved: whether the first-contact sandbox offers enough affordances to discover without instruction; how to compare goals across players without imposing a goal; and whether a hold-out topology tests transfer rather than memorization.
