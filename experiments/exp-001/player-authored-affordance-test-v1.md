# Player-authored affordance test v1

**Date:** 2026-12-19  
**Status:** design proposal; not implemented or playtested  
**Decision:** Treat The Listening Span as a test fixture, not as evidence of a novel game experience.

## Research question

Can a player use observations and interventions to discover a general property of the world, then create a meaningful use that is not specified as the intended solution by the designer?

This is stricter than solving a puzzle, predicting a hidden state, or transferring a known rule to a second designer-selected gate.

## Why the current scenario is insufficient

The current Listening Span asks the player to infer vibration transmission and use it to open a gate. Even if the player succeeds through a transferable model, the experience can still be a conventional environmental puzzle with a hidden physical rule and a designated target.

The current deterministic mechanism is authored in advance (mass, stiffness, damping, connections, impulse and a thresholded sensor). It is useful for testing legibility and transfer, but it does not demonstrate emergent physics, autonomous rule discovery, or an unprecedented experience.

The existing Godot prototype is also a text-input demo backed by three explicit MockInteractionResolver branches. It has no playable vibration model or player-facing discovery loop. The 108-test CI result verifies infrastructure and existing regression tests, not this scenario.

## Competing hypotheses

- **H0 — Recipe/puzzle account:** players mainly search for the intended gate-opening configuration. Any apparent discovery can be explained by learning a designer-authored solution.
- **H1 — Transfer account:** players infer a reusable causal property and correctly predict an untried configuration.
- **H2 — Affordance authorship account:** beyond H1, players invent a use or goal that was not specified by the scenario and create a persistent new action possibility with it.

H2 is the claim most closely aligned with the project vision. H1 is necessary evidence but is not sufficient.

## Minimal discriminating experiment

Use the same small deterministic vibration model, objects, action vocabulary, observation quality and action budget in two conditions:

1. **Goal-directed condition:** a visible gate/route is the explicit objective. The task is to infer the mechanism and open it.
2. **Open affordance condition:** no single gate or prescribed endpoint is presented. The player is asked to investigate the room and make something useful happen, with the ability to define what counts as useful.

Do not change the underlying physical model between conditions. Record all actions, observations, state changes, resets and player explanations. Randomize condition order if the same participant experiences both; otherwise use matched participants and report the limitation.

A later fixed-recipe comparison may be useful, but it must not be confused with the primary question. The first comparison isolates whether removing the prescribed endpoint changes player behavior.

## Evidence to collect

Keep these measures separate:

- **Mechanism prediction:** before feedback, does the player correctly predict an untried intervention?
- **Transfer:** does the prediction survive a materially different object arrangement?
- **Player-authored use:** does the player propose a use/goal not listed in the task or implementation's authored objective set?
- **New affordance:** does the proposed use correspond to a persistent state or action that was previously unavailable?
- **Causal explanation:** can the player explain which intervention made the difference, including a counterexample?
- **Agency and value:** does the player report that they created a possibility rather than guessed the intended answer? Record concrete examples and negative cases, not only a rating.
- **Search behavior:** actions, resets, dead ends, and time to first defensible hypothesis.

A player-authored use must be judged against a preregistered inventory of task prompts and authored objectives. Do not call an outcome novel merely because its exact action sequence was not anticipated.

## Falsification and negative outcomes

- If players converge on one gate solution and do not invent other uses, H2 is unsupported even if H1 passes.
- If players succeed but cannot predict an untried intervention, classify the result as successful search, not mechanism discovery.
- If open-ended players become aimless or cannot identify meaningful opportunities, removing the goal did not improve the experience.
- If the only "new" use is an obvious side effect already listed in the authored affordance inventory, it does not count.
- If qualitative feedback is ambiguous, fix observability before adding more objects or AI.
- If a property-only model and a fixed recipe produce indistinguishable player behavior, the dynamic representation has not shown player value.

## Implementation gate

Before building a large simulation or adding an AI resolver:

1. Specify the deterministic vibration equations/transition semantics and observation mapping.
2. Implement a replayable action-observation trace.
3. Implement the two task conditions over the same model.
4. Add scripted positive, negative, misleading-cue and transfer traces.
5. Verify that the open condition permits at least two genuinely distinct persistent uses without adding pair-specific rules.
6. Only then conduct a small formative human playtest. Treat it as qualitative feasibility evidence, not a population-level claim.

The first prototype should be small enough that every state transition can be inspected. The goal is not maximal physics fidelity; it is a controlled test of whether player inference creates new usable possibilities.

## Alternatives considered

- **Immediately implement a full vibration simulation:** deferred because it would lock in one puzzle-shaped experience before testing the key distinction.
- **Add an AI-generated resolver:** rejected for this gate; AI-generated explanations or interactions do not establish player-authored affordances.
- **Expand into a large sandbox:** deferred because many variables would make failures hard to interpret.
- **Keep only the gate-opening scenario:** retained as the goal-directed control condition, not as the sole experience.

## Sources and scope

- [Player Discretion is Advised: Designing for Rule-Changing Play (CHI 2026)](https://hcirxiv.org/2026.chi.1426/) — relevant precedent for player discretion and rule-changing play. Reviewed as a design reference, not reproduced.
- [People use fast and flat simulation to reason about new games (Nature)](https://www.nature.com/articles/s41586-026-10722-1) — supports separating a running simulation from how people understand and reason about unfamiliar games. Reviewed as a research reference, not reproduced.
- [DiG-bench](https://arxiv.org/abs/2608.12593) and [Lab-Games](https://arxiv.org/abs/2612.09581) — adjacent discovery-evaluation precedents already catalogued in Discovery Benchmark v1; not reproduced here.

## Current result

No implementation, scripted trace, or human playtest was performed for this proposal. This document changes the experiment's evaluation gate only. No claim of novelty, discoverability, or fun is made.


## Addendum — capability expansion and player empowerment (2026-12-19)

A candidate player-authored use must be evaluated by what it enables next, not just by whether it creates a new state or succeeds once. Add separate measures for capability delta (new actions/goals available after the use), future option value (whether it enables further player-selected experiments), semantic legibility (whether the player can explain the capability), persistence/reproducibility, and player-authored intent. Do not collapse these into one score.

This distinction is motivated by research on 29,493 Little Alchemy 2 players, which reports exploration driven partly by objects that empower further creation ([study](https://pubmed.ncbi.nlm.nih.gov/37488401/)). This is also a warning: merely adding another combination or recipe is not sufficient differentiation. See [player empowerment and agency measurement](../../research/player-empowerment-and-agency-measurement.md).

The open-ended condition must also be monitored for aimlessness and overload. Removing a prescribed goal is not itself evidence of increased agency or enjoyment.
