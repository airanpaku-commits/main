# A-to-B integrated phase contract v1

**Date:** 2026-12-24  
**Status:** reconciliation design; not implemented or human-tested.

## Decision

The pilot is one participant session with four ordered cognitive/game phases, not two independent trial sessions:

1. `discovery_a` — unprompted exploration and intervention in topology A.
2. `model_commitment` — participant explains the proposed causal relation, alternative explanation and counterfactual; no correctness feedback.
3. `forecast_b` — topology B is shown in its initial state; participant commits predictions for the predeclared visible response targets before any B mutation or strike.
4. `transfer_b` — forecast is immutable; participant may intervene, strike and observe. Reveal forecast outcomes only at the protocol-defined point.

The existing B coordinator's `forecast_trial` maps to **forecast_b**, and `holdout_transfer` maps to **transfer_b**. It does not replace A discovery or model commitment.

## State transition contract

| Current state | Event / guard | Next state | Required invariant |
|---|---|---|---|
| `not_started` | explicit recording consent accepted | `discovery_a` | recorder starts; participant may explore A |
| `not_started` | recording declined | `discovery_a_unrecorded` | same gameplay; no recorder, trace, save or export |
| `discovery_a` | participant elects to continue | `model_commitment` | A trace is closed to further mutation only if the task protocol requires it; no answer feedback |
| `model_commitment` | explanation + alternative + counterfactual submitted | `forecast_b` | commitment immutable; B not yet mutated |
| `forecast_b` | complete forecast over exact visible target set | `transfer_b` | forecast event appended before enabling B action |
| `transfer_b` | action / strike | `transfer_b` | attempt precedes resolution; observation is exactly what UI displays |
| `transfer_b` | reveal permitted by protocol | `transfer_b` | reveal references earlier B forecast; no evaluator key in participant process |
| `transfer_b` | finish | `finished` | capture gate closes before save/export/delete choices |
| `discovery_a_unrecorded` | any phase transition | corresponding unrecorded state | never create a recorder later and backfill unrecorded events |

A participant who declines recording must still complete the same A-to-B task. Do not make recording consent a condition of play.

## Event chronology

For recorded sessions, use one append-only session timeline:

- `session_started` with build/scenario version and public A projection fingerprint;
- A-phase action attempts, resolutions and exact displayed observations;
- `phase_changed(discovery_a -> model_commitment)`;
- `model_committed` with participant-authored explanation fields (only after a separate privacy review of the schema);
- `phase_changed(model_commitment -> forecast_b)`;
- `forecast_committed` referencing neutral B target IDs;
- `phase_changed(forecast_b -> transfer_b)`;
- B-phase action attempts, resolutions and exact displayed observations;
- `outcome_revealed` referencing the earlier forecast sequence;
- `session_finished` closing capture.

If the current recorder schema cannot represent these phase names or model commitment fields without weakening validation, version the schema explicitly. Do not overload `holdout_transfer` to mean the entire A-to-B session.

## Current implementation mismatch — verified source audit

At current main HEAD `8f9fbf278fb907928096eff226d0658cc92d4b07`:

- `HeldOutRoom.grant_recording_consent()` starts `SessionRecordingSession` directly in phase `holdout_transfer`.
- The room records drag attempts/resolutions and participant observations after consent.
- `strike()` uses the fixture source vertex and derives display strings through `ParticipantObservationPresentation`.
- There is no A-phase state, model-commitment UI/event, B forecast commitment, or coordinator gate before B mutation/strike in this room.
- The room's current input scene is B-only; Backspace returns to the separate spatial room rather than running an integrated A-to-B pilot.
- The B coordinator contract remains a design document; no coordinator implementation was found in the script inventory.

Therefore the existing 487-test result verifies the current recording/trace components and room smoke path, not this integrated research protocol.

## Alternatives considered

1. **Treat A and B as separate sessions:** rejected because it loses the continuous discovery-to-transfer chronology and complicates consent/trace linkage.
2. **Ask for a B forecast before any A exploration:** rejected because it changes the research question from transfer of an A-discovered model to generic B prediction.
3. **Reuse the existing B `forecast_trial` as the whole experiment:** rejected because it cannot represent A exploration or model commitment.
4. **Use the four cognitive phases above, with B coordinator states nested in the last two:** selected. It preserves unprompted A discovery and the B pre-intervention forecast invariant.

## Required tests before participant UI

- recording declined: A and B remain playable; no recorder or later backfill;
- consent accepted: A events precede model commitment and B forecast;
- model commitment cannot be edited after B forecast begins;
- B topology mutation and strike are rejected until forecast is complete;
- B forecast covers the exact visible target set and commits exactly once;
- every B action attempt precedes its resolution; rejected and cancelled attempts remain distinct;
- observation event payload equals the exact presentation DTO rendered;
- reveal references the B forecast event and is emitted only after the allowed point;
- finish closes all capture methods;
- actual exported JSON round-trips the four phase sequence and excludes evaluator sentinel, semantic roles, answer key and filesystem paths;
- a declined-recording trace cannot be created by save/export APIs.

## Readiness consequences

The pilot remains blocked. Before recruitment:
1. implement the versioned session phase model and coordinator;
2. integrate A and B rooms without passing evaluator data to participant code;
3. add the end-to-end tests above;
4. run a full scripted A-to-B rehearsal and inspect the exported bytes;
5. declare the actual deployment target and manually verify the intended build.

No human result, transfer result, novelty claim or enjoyment claim follows from this design.
