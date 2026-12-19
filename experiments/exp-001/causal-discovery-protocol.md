# Experiment 002 — Causal Discovery Under Intervention

**Status:** protocol drafted; implementation and agent evaluation not yet run  
**Date:** 2026-12-19

## Research question

Can a resolver infer a previously unlisted interaction from object properties and controlled observations, distinguish causal effects from correlation, and produce a state transition that expands the player's available actions?

## Hypotheses

- H1: A resolver given object descriptions and intervention outcomes can propose an interaction absent from the baseline examples.
- H2: Paired interventions reduce false causal claims compared with passive co-occurrence.
- H3: An accepted interaction creates a persistent downstream affordance that changes reachable player actions.

These are hypotheses, not results.

## Baselines

1. **Fixed baseline:** current MockInteractionResolver, with explicit water/metal, battery/metal, and rope/wood branches.
2. **Property-only baseline:** a deterministic candidate generator using declared properties and generic operation primitives, with no pair-specific recipes. Its primitives must be documented as prior knowledge.
3. **Candidate resolver:** optional later adapter. No paid API, external inference endpoint, or external cost. Do not connect an AI adapter until an approved zero-cost/local path is available.

## Controlled scenario design

Create matched worlds from the same initial snapshot. For each candidate relation:
- **Treatment:** perform the proposed intervention on the candidate cause.
- **Control:** repeat with only that cause absent or disabled.
- **Negative control:** vary an unrelated property while the proposed cause is absent.
- **Persistence check:** apply the accepted transition, take a fresh snapshot, and test the downstream action.
- **Replay check:** resubmit a proposal based on the old revision and verify rejection without duplicate resource consumption.

Co-occurrence is not sufficient evidence. A relation needs an intervention and a matched counterfactual.

## Split and leakage prevention

Keep the existing water/metal, battery/metal, and rope/wood examples in the known set. Freeze at least one object pair and one property combination as hold-outs before candidate evaluation. Do not expose expected hold-out outcomes to candidate rules or prompts.

## Acceptance criteria

| Dimension | Minimum evidence |
|---|---|
| Novelty | Candidate is absent from explicit baseline examples and is not a renamed equivalent |
| Causal support | Treatment succeeds; matched control and negative control do not produce the same result |
| Validity | Malformed, out-of-range, contradictory, or stale proposals are rejected |
| Persistence | Result survives snapshots and affects a later action |
| Generalization | A frozen hold-out succeeds without pair-specific code |
| Player value | A human discovers/uses the affordance and reports a meaningful change in choice or strategy |

Automated tests can establish validity and persistence, not whether the experience is fun. Player value remains unmeasured until actual play sessions.

## Data to record

For every case, store initial snapshot, intervention, control, resolver input, raw proposal, validation result, resulting snapshot, history/revision, downstream action availability, and why the case is or is not causal.

## Risks and limitations

- Generic operation primitives may encode hidden assumptions; document every primitive.
- A generated explanation can sound causal without identifying an intervention effect.
- Small hand-designed hold-outs cannot establish broad generalization.
- A technically novel transition may not be interesting.
- No AI model is connected; no model-performance claim is possible.

## Decision gate

Implement the paired-intervention harness first. Only after deterministic controls are reliable should a resolver be evaluated. Do not introduce a paid API or claim novel interaction generation from hand-authored proposals.


## 2026-12-19 — Harness design refinement

Before implementing the paired-trial runner, freeze the evaluation contract to avoid accidental leakage:

1. **World cloning:** a trial must start from an identical deep-copied initial snapshot, property schema, revision, and relevant history policy. Do not clone by re-running the current constructor and assuming it remains equivalent; constructor defaults are part of the current game prior.
2. **Intervention isolation:** Treatment, Control, and Negative Control differ in exactly one declared intervention. Record the intervention itself and the resulting state delta separately.
3. **Candidate isolation:** the candidate resolver receives only the public object/property descriptions and the current trial snapshot. It must not receive the hidden expected outcome, case label, or hold-out answer.
4. **Primitive disclosure:** every generic operation primitive (for example transfer, attach, heat, conduct, constrain) is prior knowledge. Publish the primitive inventory before evaluating hold-outs. A primitive that encodes a specific object pair is a recipe and disqualifies that case from the property-only baseline.
5. **Hold-out freeze:** publish stable case IDs and hashes of hidden expected outcomes before running candidate evaluation. Keep the answer key outside resolver input. Record any later changes as a new benchmark version, never silently replace cases.
6. **Scoring separation:** report structural validity, intervention effect, counterfactual specificity, persistence, hold-out generalization, and player-value evidence as separate fields. Do not collapse them into one success percentage.

### Implementation gate

The current WorldState constructor creates a fixed initial object set and initializes property specifications internally. A harness that simply calls WorldState.new() for each arm and then mutates fields could accidentally inherit constructor defaults or omit schema/history state. Before implementing a reusable runner, introduce an explicit, validated world-cloning/initialization contract and test that cloned worlds are deeply independent and byte-for-byte equivalent in their initial snapshot and schema. This is a prerequisite, not evidence of causal discovery.

No paired-trial runner was implemented in this session. This refinement records a design risk found during source inspection.


## 2026-12-19 — Explicit deep-clone contract implemented

Added `WorldState.deep_clone()` to copy objects, dynamic property specifications, revision, and complete history using recursive duplication. The constructor still runs to initialize the class, but its default world data is replaced immediately; no assumption is made that constructor defaults equal a trial baseline.

Added a regression test that creates a dynamic property and history, clones twice, checks snapshot/schema/history/revision equivalence, then mutates nested object data, nested schema data, nested history data, and the clone history array. Source and sibling must remain unchanged.

This establishes a reproducible matched-trial starting point, not causal discovery. Resolver-input isolation and hidden hold-out answer separation remain separate future work.


## 2026-12-19 — Deep-clone regression and correction

The first CI run for the clone-isolation test exposed a real defect: nested history mutation leaked from a clone back into the source. Run #16 reported **84 passed, 1 failed**. The failing assertion was specifically `nested history mutation does not affect source`; import and main-scene smoke tests passed.

The initial implementation used `history.duplicate(true)` on a typed `Array[Dictionary]`. That did not provide the isolation assumed by the test for nested values in this case. The test also had a weak sibling-equivalence assertion whose `or` branch made it pass whenever the clone equaled the source; that assertion was corrected.

Correction: `WorldState.deep_clone()` now recursively copies Dictionary and Array values explicitly for objects, property specs, and each history entry. The test now requires exact initial history equality and separately mutates nested history in the clone, asserting that both source and sibling remain unchanged.

Commits:
- `884165e` — explicit recursive deep copy
- `896afe3` — stronger source/sibling history isolation assertions

Runs #17 and #18 were observed queued after these commits. Their final outcomes and test counts are not yet known. This correction is not considered verified until their job logs confirm it.

Research implication: the failed test was useful evidence that a matched-trial clone must test nested mutation of every state-bearing structure, not only top-level equality. No causal discovery or player-value claim follows from this infrastructure fix.


## Correction to clone regression diagnosis (2026-12-19)

The first diagnosis that recursive duplication itself was failing was premature. Run #17 logged 84 passed / 1 failed; Run #18 logged 84 passed / 2 failed. Both failures concerned the nested-history assertions. Re-inspection of the fixture showed the test mutated `history[0]`, which is the property-registration record (value 1), while asserting that the proposal record (value 2) remained unchanged. The proposal record is at `history[1]`.

The test now mutates and checks `history[1]`. This is a test-index correction, not evidence that the recursive copier was defective. The recursive copier is retained pending the new CI result. [Run #17](https://github.com/airanpaku-commits/main/actions/runs/50409904573), [Run #18](https://github.com/airanpaku-commits/main/actions/runs/50409906697), [Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311).



## Run #19 verified result (2026-12-19)

[GitHub Actions Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311), commit `5bf8826`, completed successfully. The job step summaries show Project Import, Main Scene Smoke Test, and Domain Tests succeeded. The decoded job log confirms **TEST SUMMARY: 86 passed, 0 failed**. The corrected nested-history isolation assertions passed, including source and sibling isolation. Runs #16–#18 remain recorded as failed; the history is not overwritten. This validates the corrected clone regression test on this commit, not the causal discovery runner or player-value claims.


## 2026-12-19 — Matched-trial runner implementation

Added `prototypes/exp-001-godot/scripts/matched_trial_runner.gd`. The runner requires exactly the three named arm callbacks, deep-clones the same baseline separately for each arm, captures the initial snapshot/schema/revision/history before intervention, then invokes each callback with only that arm's WorldState. Arm labels and expected outcomes are not passed into callbacks.

The new test uses a registered `wood.heat_level` candidate property. Treatment sets it to 1, Control leaves it unchanged, and Negative Control changes the unrelated existing `wood.wet` property. It asserts matched initial snapshots/schema, expected arm-specific deltas, and that the baseline remains unchanged.

Limit: this is a harness for controlled interventions, not a causal-discovery algorithm. Callback code is still authored by the experimenter; no hidden hold-out answer store, hash freeze, resolver DTO, randomization, or automatic causal score exists yet. A callback can still contain arbitrary logic, so property-only generalization remains untested.


## Matched-trial runner CI result (2026-12-19)

[GitHub Actions Run #21](https://github.com/airanpaku-commits/main/actions/runs/50418001426), commit `f98739e27356f23b09c5897550c70221ceca10b9`, completed successfully. Job `test` and its Project Import, Main Scene Smoke Test, and Domain Tests steps all completed successfully. The decoded job log confirms Godot 4.4.1 and **TEST SUMMARY: 97 passed, 0 failed**. New matched-trial assertions for the three callable arms, equal initial schema, frozen-baseline isolation, and independent world instances appear as PASS lines. Run #20 for the runner-only commit was still in progress at the latest query; Run #21 covers the runner plus test changes. This is a code/test result only; later documentation commits were not independently tested. No failures occurred in Run #21, so no fix/retry was needed.


## 2026-12-19 — Resolver-facing blind trial API

### Question and hypothesis
Can the trial harness reduce accidental answer/label leakage by exposing a resolver API that accepts only a cloned trial snapshot and that arm's public context, while keeping arm labels in the evaluator's outer result?

### Decision
Added `MatchedTrialRunner.run_blind()`. Unlike the original experimenter-supplied world-mutating Callables, this API invokes a candidate resolver with exactly two arguments: a deep-copied public snapshot and a deep-copied public context. The runner validates the returned proposal through `WorldState.apply_result()` and returns per-arm acceptance, resulting snapshot, revision, and history. It does not accept an answer key parameter.

### Tests
Added a deterministic test resolver for treatment, no-op control, and unrelated-property negative control. It checks that the resolver context has no `arm`, `expected_outcome`, or `answer_key` fields; the proposal is still validated; and the frozen baseline is unchanged.

### Limitation
This is an API-level separation, not a security sandbox. A GDScript Callable can capture external state in its closure, and callers supply the public contexts. The test only verifies the arguments passed by this runner; it does not prove that arbitrary resolver code cannot access globals, files, or hidden data. Do not use this as an adversarial isolation boundary.

### Research rationale
CausalGame (ICML 2026, PMLR 306) evaluates active experiment design under hidden confounding, selection bias, and noisy measurement, and reports that tested frontier LLMs did not reliably recover required causal relations. CausaLab (2026-05-25) further separates predictive task accuracy from recovery of the underlying mechanism. These findings support evaluating evidence and mechanism separately from output success.

Sources:
- https://proceedings.mlr.press/v306/chen26l.html
- https://arxiv.org/abs/2605.26029

### CI
The latest verified prior run remains [Run #21](https://github.com/airanpaku-commits/main/actions/runs/50418001426), whose job log reports 97 passed / 0 failed. New code commits `0f1c423` and `20147de` were pushed after Run #21. Their CI result is pending at the time of this record; no new test count is claimed.

### Next step
Inspect the new CI logs. If successful, freeze versioned hold-out scenario IDs and hash evaluator-only answer records. Then evaluate a documented property-only baseline. Do not claim secure resolver isolation or causal discovery from this interface alone.


## 2026-12-19 — Resolver context enforcement correction

The earlier blind-resolver test asserted that evaluator fields were absent from a test fixture; it did not prove that the runner stripped or rejected them. Source inspection found that `run_blind()` passed arbitrary public-context dictionaries unchanged. This invalidates the stronger interpretation of that earlier test, while leaving its narrow observation (the resolver received the supplied fixture) intact.

The runner now defines a strict top-level context allowlist: `observations` (Dictionary), `available_primitives` (Array), and optional integer `budget`. Any unknown field, including `answer_key`, is rejected before resolver invocation. The resolver test fixture now follows this shape, and a negative test supplies an answer key and expects rejection.

This still does not guarantee semantic blindness: evaluator facts can be encoded in allowed observations, primitive names/definitions may encode specific recipes, and Callable closures can access captured state. Thus the term “blind” means only schema-limited explicit inputs, not a secure or adversarially isolated experiment. A process boundary and frozen evaluator-side hold-out store remain future work.

Run #23 (commit `20147de`) verified 107 passed / 0 failed, but it predates the allowlist change. Run #24 (commit `1d79b6d`) is the first CI run covering this correction and must be checked before claiming success.


## Public-context allowlist CI result (2026-12-19)

[Run #24](https://github.com/airanpaku-commits/main/actions/runs/50431365288), commit `1d79b6d`, failed in Domain Tests: **98 passed / 1 failed**. Project Import and Main Scene Smoke Test succeeded. The failure was expected from an incomplete migration: the runner required `observations` and `available_primitives`, while the pre-existing resolver fixture still supplied `target/property/value` at the top level. The test fixture was updated to the new envelope and a negative `answer_key` rejection case was added.

[Run #25](https://github.com/airanpaku-commits/main/actions/runs/50431380111), commit `1d03132`, completed successfully. All job steps succeeded and the decoded job log reports **108 passed / 0 failed**. The failure of #24 remains part of the history. The successful result only verifies schema enforcement and tests; semantic blindness and process isolation remain unproven.


## 2026-12-19 — Public benchmark boundary correction

Repository inspection confirms the repository is public. A committed answer key remains readable even if stored in a separate file; publishing its hash only commits to integrity and does not provide secrecy. Therefore the earlier proposal to freeze hashes of evaluator-only answers in this repository is not a genuine blind-evaluation design. The public-context allowlist is only a top-level schema check, and Callable closures remain ambient-code capable.

Decision: label in-repository scenarios as transparent public regression/development cases. A true private evaluation requires evaluator ground truth outside the public repository and a separately controlled runner. Do not claim a blind hold-out until that boundary exists. See [Discovery Benchmark v1](discovery-benchmark-v1.md).

Research update: DiG-bench (2026-08-12) is directly relevant because it presents 70 games with unknown transformation rules and unknown win conditions, with 21 public and the remainder private. Lab-Games (2026-12-06) separates task performance from mechanism understanding and uses replayable logs. These suggest that Beyond Fixed Rules should evaluate player discovery and mechanic exploitation, not just resolver output correctness.

No code or benchmark cases were executed in this session. Next: implement a transparent public scenario/replay format, then a pair-independent property-only baseline. Keep player discovery as a separate eventual human study.
