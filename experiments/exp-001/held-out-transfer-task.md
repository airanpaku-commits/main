# Held-out transfer task — Experiment 001

Status: partial model implementation. The B fixture and model-level tests exist; no rendered scene, evaluator, participant session, or human result is claimed.

## Research question

After discovering that a continuous passive cable path carries a strike in topology A, can a player independently construct the same causal relation in a structurally different topology B, without a recipe or demonstration?

## Learning target

The intended transferable relation is deliberately narrow:

> A strike can influence a target only when a continuous, reciprocal physical path connects the source to that target.

This is a rule of this prototype's authored model, not a claim about real-world vibration. Port compatibility, capacity, coupling, mass, stiffness, damping, and qualitative thresholds remain authored assumptions.

## Topology A — discovery

- One source component has one contact.
- One cable has two endpoints and one internal reciprocal transfer link.
- One receiver has one contact.
- The cable is attached between source and receiver.
- The player may inspect, strike, detach, and reattach endpoints.
- The player is not told the transfer rule or the target recipe.

The initial scene is a simple chain. The player can observe the response before and after a connection intervention.

## Topology B — held-out transfer

Use different component identities and a different graph shape:

- A source block is attached to a central junction component.
- The junction has three compatible contacts.
- One branch is already connected to a decoy resonator.
- A second cable is attached to the junction on one end; its other end is free.
- The designated target is a suspended plate on a separate branch, not adjacent to the source in the layout.
- The player must decide whether and where to connect the free cable end so the source can influence the target.

This is non-isomorphic to the simple source–cable–receiver chain: the held-out scene contains a degree-three junction and a decoy branch. Object identities and screen positions differ. The causal relation under test remains path continuity.

Do not implement object-name-specific rules. The evaluator may know the designated source and target IDs, but those IDs and the expected outcome must not be passed to the interaction resolver or shown as an answer cue.

## Trial sequence

1. **Unprompted A:** neutral exploration; no explanation of compatibility or path continuity.
2. **A prediction:** before each strike, allow the participant to predict which visible objects will respond. Prediction capture is separate from action input.
3. **A intervention:** permit endpoint manipulation and observation.
4. **Transition:** replace the room with B without showing the solution. Do not carry over a highlighted target path.
5. **B prediction:** require a prediction before the first intervention.
6. **B transfer:** permit the same interaction vocabulary. Record first valid target-reaching topology and all failed attempts.
7. **Explanation:** ask what made the target respond, without suggesting the path-continuity answer.
8. **Agency check:** ask whether the participant felt they changed the system or discovered a hidden intended solution.
9. **Debrief:** disclose all authored compatibility, capacity, coupling, and physics assumptions.

## Measures

Keep separate:
- unaided transfer success (binary);
- interventions until first valid target path;
- time to first valid target path;
- prediction accuracy before first B intervention;
- whether the explanation identifies a continuous path rather than object names or a memorized gesture;
- recovery after rejected attachment;
- subjective agency, curiosity, frustration, and enjoyment.

Do not collapse these into one score. Completion without a causal explanation is task success, not evidence of causal understanding. An explanation without successful intervention is partial evidence only.

## Falsification and controls

- A participant repeats the same gesture despite the changed branch structure: no transfer evidence.
- Success follows explicit hint or demonstration: report assisted, not unaided, transfer.
- Participant selects the target because it is visually highlighted: invalid trial design.
- Rejection feedback reveals the correct target or compatibility category: information leakage.
- B is solved by a single obvious adjacency cue: redesign the layout before recruiting.
- If participants describe the task as finding the designer's hidden answer, the agency hypothesis is weakened.
- Include a negative-control target that is visually plausible but remains disconnected; verify it does not respond until a continuous path exists.

## Engineering gates before recruitment

1. Implement B as data-driven component/port definitions; no component-name conditionals.
2. Verify B's graph is non-isomorphic to A and document a canonical graph signature.
3. Verify the same generic attach/detach operations work in A and B.
4. Verify path response in both directions for a connected passive path.
5. Verify the decoy branch remains silent when disconnected from the source.
6. Verify target scoring is evaluator-only and not included in participant-facing traces.
7. Add pre-intervention prediction capture for B.
8. Add scene-level input tests for mouse and touch, including rejection and cancellation.
9. Run a dry-run usability inspection before recruiting.
10. Obtain explicit recording consent; no trace persistence or export without separate consent.

## Decision

Implement and test the held-out topology and evaluator boundary before adding AI, more mechanics, or a participant-facing goal editor. A formative pilot of 5–8 people may identify legibility failures but cannot establish statistical generality or historical novelty.

## Limitations

This specification has not been validated for difficulty, visual ambiguity, or physical plausibility. A degree-three junction may make the target path too easy or create arbitrary capacity bottlenecks. The vibration model is a strongest-path heuristic, not a time-domain wave simulation. The task tests transfer of one authored relation, not open-ended causal invention.


## Implementation progress — 2026-12-22

A first data-driven Topology B fixture now exists in `prototypes/exp-001-godot/scripts/held_out_transfer_fixture.gd`. It registers a source, three-contact junction, attached decoy resonator, second cable with one free endpoint, and suspended target using the generic `PortTopologyGraph` API. The junction's authored internal link connects only the source and transfer contacts; the decoy contact is deliberately isolated. The fixture supplies illustrative physical parameters separately to the existing adapter.

The test runner now checks graph size/degree, generic adapter compatibility, silence of the unconnected target and decoy, source-to-target response after generic attachment, continued decoy silence, and reverse propagation. This is model-level engineering only: there is no rendered B scene, participant-blind evaluator, prediction capture, or human evidence. The code commit's Actions lookup returned no runs and combined commit status returned no checks at the time of this update; test results are therefore pending/unverified. Do not treat the existing Run #205 result (378/0 on an earlier SHA) as evidence for this change.


### Model fixture verification — 2026-12-22

The first model-only B fixture and regression assertions are verified by [Run #209](https://github.com/airanpaku-commits/main/actions/runs/51021815364), testing code/test commit `56db791257d8e6958bae9ea83df127fee3129514`. Godot 4.4.1; all eight workflow steps succeeded; decoded log: **390 passed / 0 failed**. This verifies the graph/adapter behavior and decoy negative control. It does not satisfy the rendered-scene, evaluator-isolation, prediction-capture, dry-run or participant gates above.

## Session 83 implementation update — playable room and alternate route

Topology B is now a separate playable room linked from the experiment menu. It reuses the same generic port graph/controller/adapter contract as A. The free endpoint can be dragged and the source can be struck to inspect qualitative observations.

A task-validity review found the first B layout too constrained: the suspended target was the only free compatible destination. To avoid a forced answer, the junction's decoy contact now has capacity two. The player can attach the free cable end to that alternate route; this should activate the decoy while leaving the suspended target silent. The same endpoint can then be reattached to the target, after which the target should respond and the decoy should stop. This tests recovery and causal discrimination more meaningfully than a single available destination.

Run #218 verifies the first playable scene/menu version at 401 passed / 0 failed (Godot 4.4.1), but does not cover this alternate-route expansion. Run #221 failed before tests ran due to a duplicate local variable in the added regression function; commit `6f2c7b0` fixes that parse issue. The current expanded behavior remains unverified pending a matching Actions log.

The room currently supports mouse only. Prediction capture, evaluator separation in the live scene, touch testing, usability dry run and human evidence remain outstanding. The decoy route is an authored game rule, not a physical claim.


### Session 83 CI result

[Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483) verifies the alternate-route implementation/test SHA `6f2c7b0e2b150fb992df5143265644717f9cfe3b`: all eight steps succeeded; Godot 4.4.1 decoded log reports **404 passed / 0 failed**. The explicit assertions confirm the wrong junction route activates the decoy but not the target, then the same endpoint can be moved to the suspended target, which responds while the decoy stops. This is a deterministic authored-model test, not evidence of human unaided transfer. Later documentation commits are not covered.


## Session 84 readiness audit — 2026-12-22

The rendered B room and alternate decoy route are implemented and verified by [Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483): Godot 4.4.1, all eight job steps successful, decoded log **404 passed / 0 failed** on test SHA `6f2c7b0e2b150fb992df5143265644717f9cfe3b`. The run includes isolated tests for forecast validation, phased recording, recording consent, separate persistence/export consent, and participant-safe export.

A source audit found these systems are not integrated into `held_out_room.gd`: B has no pre-intervention forecast gate, consent UI/session lifecycle, or participant event trace. The live room also has not established an evaluator boundary that keeps fixture target/source/decoy identifiers and answer knowledge out of participant-facing interfaces and exports. `MatchedTrialRunner.run_blind` is only an API boundary; a Callable can still capture hidden state and it is not a security sandbox.

**Recruitment gate remains closed.** Next implementation must connect explicit recording consent, a B prediction committed before the first intervention, action/outcome phase events, and separate consent for local persistence and export. Test synthetic sessions end-to-end and prove that no data is written or exported without the corresponding consent. No participant data has been collected. See [Session 84 audit](../../devlog/2026-12-22-session-84.md).


## Session 85 readiness recheck — 2026-12-22

The latest directly verified relevant Actions run remains [Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483), testing `6f2c7b0e2b150fb992df5143265644717f9cfe3b`: all eight steps succeeded; decoded Godot 4.4.1 log reports **404 passed / 0 failed**. Current documentation HEAD `75703a0f822fe1bdd9cb0bc0de1aa9e9d968721b` has no commit-scoped push run. No repository-wide newest-run claim is made.

Source recheck confirms B is playable but not a measured trial: `held_out_room.gd` has no B prediction gate, consent UI/session wrapper, or event recording. The fixture dictionary includes evaluator-oriented source/target/decoy identifiers, so keeping them out of the visible UI today is not sufficient to establish evaluator isolation. Existing consent, prediction and trace tests are isolated unit/model tests, not proof of B integration.

**Implementation decision:** create a dedicated trial coordinator. B-specific forecasts must be committed in `forecast_trial` before any topology mutation; only then transition to `holdout_transfer`. Keep the room/controller unaware of the evaluator's designated target. Record only participant-visible identifiers and actions. Finish capture before presenting separately consented persistence/export. Use synthetic sessions to prove all default-deny paths before any dry run.

No runtime or test changes and no local test execution occurred in Session 85. No participants or traces were collected. Recruitment remains closed.


### Recorder chronology correction — 2026-12-22

B forecasts are committed during `forecast_trial`. The participant then enters `holdout_transfer`, makes interventions, and only afterward receives the outcome. The recorder's previous same-phase outcome restriction made this sequence impossible to represent. It is now permitted for `outcome_revealed` to reference an earlier forecast from a prior phase; sequence ordering, exact target-set matching, and one-time reveal remain enforced. The reveal event is labeled with the active transfer phase. This does not yet implement the B coordinator or satisfy the consent/evaluator boundary gates. See [Session 86](../../devlog/2026-12-22-session-86.md).


### Session 86 verification

The recorder chronology correction is verified by [Run #229](https://github.com/airanpaku-commits/main/actions/runs/51069022298) on `922d52f4cf070dcf614e0c476a4dca3cc30ac450`: all eight steps succeeded, Godot 4.4.1, **405 passed / 0 failed**. [Run #230](https://github.com/airanpaku-commits/main/actions/runs/51069158907) verifies the subsequent documentation commit with the same result. Intermediate failures #227 (403/1) and #228 (402/3) were caused by the partially removed same-phase guard; they are retained in [Session 86](../../devlog/2026-12-22-session-86.md). This does not close the coordinator, consent, evaluator-boundary or human-pilot gates.


## Session 87 — Coordinator boundary (2026-12-22)

The held-out B room is still not a measured trial. Its current scene constructs the fixture and consumes evaluator-oriented source/target/decoy metadata in the same application path; it does not integrate prediction capture, consented recording, or a participant/evaluator separation. A dedicated coordinator contract now defines a participant room API, a coordinator state machine, and an evaluator-only post-trial scoring boundary. This is an application boundary, not a security sandbox against same-process globals or captured state.

The B recorder starts in `forecast_trial`; a complete forecast over neutral participant-visible target IDs must be committed before any graph mutation. The participant then enters `holdout_transfer`; attempts, resolutions, and observations are recorded in chronological order. Outcome reveal may reference the earlier forecast across phases, as verified by Session 86. Recording consent is default-deny; local persistence and export each require separate affirmative consent. See [B trial coordinator contract](b-trial-coordinator-contract.md) for the complete event schema, forbidden data, test matrix, and integration sequence, and [Session 87 devlog](../../devlog/2026-12-22-session-87.md).

No coordinator code, tests, participant sessions, or human data were added in Session 87. Recruitment remains closed. Run #231 verifies the previous Session 86 test state at 405/0; it does not cover these Session 87 documents.


## Public repository constraint — Session 91 (2026-12-23)

This repository is public. Any evaluator mapping or expected answer committed here, or packaged into the participant client, is inspectable and must not be described as private ground truth. The existing B fixture's source/target/decoy metadata is therefore public regression data, not a blind hold-out.

For a genuinely blind participant trial:
- participant runtime receives only the room definition, neutral display identifiers and public interaction affordances;
- evaluator role mappings and expected relations are stored outside this repository and outside the participant package;
- a separately controlled offline evaluator scores the completed exported trace after the session;
- the evaluator artifact/version and custody procedure are documented without exposing its contents;
- if these controls cannot be maintained, report the task as a public transfer exercise, not a blind benchmark.

Neutral identifiers reduce semantic cue leakage but do not provide secrecy against source inspection. The participant/evaluator split is an application and deployment boundary, not a security sandbox.

Session 91 did not implement this separation or run new tests. See [Session 91 devlog](../../devlog/2026-12-23-session-91.md).
