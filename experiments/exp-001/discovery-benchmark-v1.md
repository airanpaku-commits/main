# Discovery Benchmark v1 — Public Protocol

**Date:** 2026-12-19  
**Status:** specification only; no benchmark cases have been executed

## Why this is a new gate

The current repository is public. Any answer key committed here is readable by a candidate with repository access. A hash in a public file proves later integrity only; it does not hide the answer. Therefore this repository cannot honestly claim a blind or secret hold-out while both candidate code and evaluator ground truth are public.

This corrects the earlier shorthand that a frozen hash plus a separate file would make the hold-out hidden. It would not.

## Research question

Can a generic, disclosed set of operations let a player or candidate discover a useful new affordance from unfamiliar object properties, without a pair-specific recipe?

The target is not merely predicting an outcome. A successful discovery must create a persistent affordance that changes what the player can do next.

## Research precedents checked on 2026-12-19

- [DiG-bench: Discovery in Games](https://arxiv.org/abs/2608.12593), posted 2026-08-12. It contains 70 independent games with unknown transformation rules and unknown win conditions; 21 games are public and the remainder are held private for evaluation. This is unusually close to the goal of players discovering rules through interaction. It shifts emphasis from an agent explaining mechanics to a player discovering and exploiting them.
- [Lab-Games: Evaluating Experimental Discovery in Coding Agents with Exact Mechanism Ground Truth](https://arxiv.org/abs/2612.09581), posted 2026-12-06. The paper describes six CPU-only environments, partial rulebooks, a fixed exploration budget, replayable logs, and separate task-performance and mechanism-understanding scores. Its abstract reports that play traces and full logs help distinguish actual discovery from success by luck or prior knowledge.
- [CausalGame](https://proceedings.mlr.press/v306/chen26l.html), ICML 2026. Its interactive scenarios include hidden confounding, selection bias, and noisy measurements; it reports that evaluated frontier models did not reliably recover required causal relations.

These are design precedents, not results for this prototype. The current notes are based on public abstracts/project pages; no external benchmark has been reproduced.

## Version 1 scope

Start with a small transparent synthetic benchmark, not an AI integration.

### Public scenario record

Each case must define:
- stable case_id and mechanism_family
- public initial object/property observations
- public action vocabulary and exact operation semantics
- exploration budget and observation interface
- expected player-facing goal, expressed as an affordance to discover rather than a recipe
- evaluator mechanism description and expected state transitions
- replayable sequence of observations, interventions, and resulting snapshots

### Splits

- known: current explicit examples (water/metal, battery/metal, rope/wood)
- development: public synthetic mechanism families for debugging
- evaluation_public: public cases used only for transparent regression; not blind
- evaluation_private: future cases stored outside this public repository if genuine blind evaluation is needed

Do not call evaluation_public a hidden hold-out. A version/hash is an integrity commitment, not confidentiality. If no private evaluator environment is available, report public generalization only.

### Candidate baselines

1. Fixed-rule baseline: current MockInteractionResolver.
2. Property-only baseline: no object-pair branches. Its operation primitives and property vocabulary must be listed before evaluation. A primitive that encodes a specific pair or outcome is a recipe and disqualifies the relevant case.
3. Human discovery baseline: a player receives the same public observations and action budget, then tries to discover the affordance. This is necessary to understand whether the mechanic is discoverable and enjoyable, not merely machine-solvable.

No model/API is required for v1. Do not add paid inference or external services.

## Metrics — keep separate

- task success: did the candidate/player reach the goal?
- mechanism understanding: can it predict outcomes on untried interventions?
- intervention quality: did selected tests distinguish competing hypotheses?
- novelty: is the mechanic absent from pair-specific baseline rules and not a renamed equivalent?
- persistence: does the discovered result survive and affect later actions?
- efficiency: attempts and resource cost to discovery
- player value: did the discovery create a meaningful new choice, strategy, or sense of agency?

A single success percentage must not merge these dimensions.

## Validity checks

- Re-run every recorded action sequence deterministically.
- Compare treatment, matched control, and negative control from identical baselines.
- Test counterfactual removal of the proposed cause.
- Test at least one downstream action made possible by the discovered state.
- Record failed and inconclusive attempts; do not score a lucky final outcome as understanding.
- Document all prior knowledge in operation primitives and baseline examples.

## Security and leakage boundary

The current GDScript Callable resolver is not sandboxed; closures can capture ambient state. The top-level public-context allowlist only rejects unknown keys. It cannot detect semantic answer leakage in allowed observations or primitive definitions.

Because the repository is public, evaluator-only answers stored in it are not secret. A genuine private evaluation requires a separate evaluator boundary (for example, a locally controlled runner with private case files). Do not create or use paid services. Until that exists, tests are transparent public regression tests.

## Decision and next step

Do not add another resolver interface layer. First implement a tiny public scenario format and replayable episode log, then implement one pair-independent property-only baseline and measure it against development/public cases. Before claiming generalization, arrange private evaluation cases outside the public repository. After a mechanic survives these checks, build one playable micro-scenario and run human discovery sessions.

## Current result

No benchmark case, property-only candidate, AI agent, or human playtest was run in this session. This file freezes the evaluation design and records a limitation found by reviewing the public repository boundary.