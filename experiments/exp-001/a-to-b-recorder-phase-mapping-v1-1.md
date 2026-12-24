# A-to-B recorder phase mapping v1.1

**Date:** 2026-12-24  
**Status:** design correction; no runtime implementation or human test.

## Correction to the v1 phase wording

The four cognitive/game phases in the pilot are not four recorder phases. The existing schema-v3 recorder design defines three ordered persisted phases:

`unprompted_exploration -> forecast_trial -> holdout_transfer`.

The pilot's `model_commitment` is a required participant action/event at the end of A discovery, not a fourth active recorder phase. This preserves the recorder's existing three-phase history while adding a typed commitment boundary.

| Pilot concept | Persisted recorder phase | Required event / gate |
|---|---|---|
| `discovery_a` | `unprompted_exploration` | A interventions and displayed observations; no forecast prompt |
| `model_commitment` | still `unprompted_exploration` | exactly one validated `model_committed` event; explanation, alternative hypothesis and counterfactual required; no correctness feedback |
| `forecast_b` | `forecast_trial` | B target set shown; forecast must be complete and committed before B mutation/strike |
| `transfer_b` | `holdout_transfer` | forecast immutable; B interventions and observations; reveal only at the preregistered point |

The `phase_changed(unprompted_exploration -> forecast_trial)` event must be rejected until a valid `model_committed` event exists. The commitment event is attributed to `unprompted_exploration`, preserving the chronology and preventing the model from being silently revised after B is shown.

## Schema decision

Do not add `model_commitment` to the recorder's phase enum. That would create a fourth persisted phase and would require reworking the existing v3 transition and forecast invariants without improving the experiment's cognitive distinction.

Instead, the implementation should add a versioned, typed `model_committed` event with strict validation. If the current schema-v3 event allowlist cannot represent it, introduce schema v4 with:
- one commitment event at most;
- required non-empty causal claim, alternative hypothesis and counterfactual fields;
- bounded text lengths and explicit normalization rules;
- no correctness labels, evaluator answer, hidden topology, semantic role IDs or scoring key;
- immutable commitment after append;
- transition to `forecast_trial` only after commitment;
- atomic replay validation and JSON round-trip;
- v1-v3 load compatibility, with old traces remaining valid and no synthetic commitment inserted.

The exact participant text is research data. Before recording it, the privacy review must decide whether free text is necessary, what is retained, and whether a structured causal-claim form can answer the research question with less sensitive data. Recording consent remains independent of playing; declining recording must not create a trace or backfill events.

## B forecast invariant

The B target set must be fixed before the participant forecasts. The committed forecast must cover exactly the participant-visible target IDs, not evaluator-only targets. B mutation, strike and outcome reveal are blocked until the forecast is complete and committed. The committed forecast is immutable. Each B outcome references the exact forecast event and target set that preceded it.

## Source and evidence boundary

- The repository's [phase-transition design](phase-transition-design.md) documents schema v3's three phases, forward-only transitions and phase-scoped forecast outcomes.
- The [v1 A-to-B contract](a-to-b-integrated-phase-contract-v1.md) correctly identifies the four cognitive/game steps, but its table currently presents `model_commitment` as a separate state. This v1.1 mapping supersedes that persisted-state interpretation while retaining the cognitive sequence.
- The current HeldOutRoom remains B-only and starts recording in `holdout_transfer`; this mapping does not claim that A/B integration exists.
- Run #316 validates the preceding code/test SHA only; it does not validate this design note or any A-to-B implementation.

## Required tests

1. Commitment is rejected before recording consent for recorded sessions; unrecorded gameplay remains possible without storing it.
2. Empty, oversized, malformed or evaluator-bearing commitment payloads are rejected atomically.
3. A second commitment is rejected.
4. Commitment is attributed to `unprompted_exploration`.
5. Transition to `forecast_trial` is rejected without a valid commitment.
6. Once forecast begins, commitment cannot be changed or appended again.
7. Forecast target IDs equal the exact visible B target set.
8. B mutation/strike is rejected until forecast commit; accepted only after commit.
9. Forecast is immutable after transition to `holdout_transfer`.
10. B outcomes reference the earlier forecast and exact target IDs.
11. v4 JSON round-trip preserves historical phase, commitment and event order.
12. v1-v3 fixtures remain loadable; no commitment is fabricated during migration.
13. Export contains only participant-approved commitment fields and excludes evaluator sentinels, answer keys, hidden topology and filesystem paths.
14. Recording-declined play creates no recorder, save, export or backfilled trace.

## Decision and next step

Use three persisted phases and four cognitive/game phases. Before implementation, inspect the actual event allowlist and replay loader, then add the smallest schema-v4 commitment event and coordinator gate. Do not modify the live room until the coordinator tests pass. Then implement one continuous A-to-B flow and test consent-declined parity, commitment immutability, exact visible target parity, and evaluator separation.

No runtime code or automated tests changed in this session. No participant has been tested. No novelty, transfer, comprehension or enjoyment result is claimed.


## Session 135 correction

Schema v3 cannot currently represent `model_committed`: `SessionEventRecorder.EVENT_PAYLOAD_KEYS` is a closed allowlist, `append_event` rejects unknown event types, and `load_json` replays through that same validator. The Session 134 proposal to add a typed commitment event therefore requires schema v4 (or an equivalently explicit versioned extension), not an unversioned v3 edit. Keep the three persisted phases and four cognitive/game steps. Use a declared A-to-B protocol profile so legacy/general sessions do not acquire a new mandatory commitment gate. Preserve v1-v3 loading without synthetic events. See Session 135 Devlog and the revised design constraints below.