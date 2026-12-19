# Player-authored goal protocol — design gate (2026-12-19)

## Status

**Design only; not implemented or playtested.** This protocol is a proposed next experiment for The Listening Span. It does not claim that the current prototype supports player-authored goals.

## Question

After learning a causal property of vibration propagation, can a player formulate and achieve a goal that was not supplied as a task by the developer, then reuse the discovered relation in a different topology?

## Hypothesis

A player can use an understood causal relation to formulate a personally meaningful goal and construct a valid action sequence that achieves it in a previously unseen arrangement. The important outcome is not merely a new state or a successful action: the player must be able to explain why the action works and transfer the relation.

This hypothesis is falsified for the tested setup if apparent novel goals reduce to choosing among developer-listed objectives, if success depends on a hidden per-goal recipe, or if the player cannot explain or reproduce the causal dependency.

## Why this is the next gate

The current Listening Span prototype has a developer-authored directed graph, a single cable-to-weight edge toggle, a fixed strike action, a frequency control, and qualitative observations. The toggle is a constrained intervention. It does not let the player create arbitrary connections, define goals, or create new uses.

The existing code and CI establish deterministic signal propagation and replayable action/observation traces. They do not establish player discovery, transfer, self-authored goals, or player value. Expanding the physics model or adding an AI resolver now would not resolve this evidence gap.

## Experimental conditions

### Phase A — Learn a relation

1. Show a small topology and the available generic actions (strike, observe, wait, and the currently supported topology intervention).
2. Before each trial, collect the player's forecast for selected nodes and confidence.
3. Allow observation and intervention. Do not show internal amplitudes or the evaluator's causal labels.
4. Ask the player to state a causal explanation in their own words, including at least one condition under which the effect should not occur.

### Phase B — Player-authored goal

1. Ask the player to state a goal in free text before attempting it. Do not offer a menu of goal templates.
2. Record the goal verbatim and have an evaluator translate it into observable success criteria **before** the attempt. The evaluator must not reveal a solution.
3. Record the player's proposed action sequence before execution.
4. Execute only actions supported by the declared generic action vocabulary. Record every state transition and observation.
5. After the attempt, ask the player to explain which causal relation made the goal possible and what would happen if a prerequisite were removed.

### Phase C — Hold-out transfer

1. Present a topology not shown during Phase A. Keep the underlying propagation rule and action vocabulary unchanged.
2. Do not expose the target node's internal parameters or expected result.
3. Ask the player to predict, plan, and pursue either the same goal class or a new self-authored goal.
4. Use evaluator-only expected outcomes to score prediction, causal explanation, and successful transfer.

## Evidence categories — do not collapse them

For each proposed goal, record separately:

- **Goal authorship:** Was the goal written by the player before the attempt, without a developer-provided objective menu?
- **Mechanical reachability:** Does a valid action sequence exist under the declared action vocabulary?
- **Player execution:** Did the player independently discover and execute such a sequence?
- **Causal explanation:** Can the player identify the necessary dependency and predict a counterfactual failure?
- **Transfer:** Can the player use the same relation in a held-out topology?
- **Player value:** Did the player report curiosity, ownership, agency, or enjoyment, with interview evidence and behavioural trace kept distinct?

A goal counts as a candidate player-authored affordance only when the goal is player-authored, mechanically reachable, and achieved by the player. Stronger evidence additionally requires a correct causal explanation and hold-out transfer. Subjective value remains a separate measure.

## Controls and anti-leakage

- **Baseline/control:** Same initial world and action vocabulary, but no relevant causal intervention or prerequisite.
- **Negative control:** An intervention that changes an unrelated property and should not enable the goal.
- **Counterfactual check:** Remove the claimed prerequisite and verify that the goal's success condition is no longer reachable or that the predicted outcome changes.
- **Hold-out:** Keep topology/parameter combinations outside the player-facing and candidate-facing information until evaluation.
- **Recipe audit:** Search code, data, prompts, and scenario text for goal-specific conditions or target-specific outcomes. Any such mapping is a fixed recipe and must be disclosed.
- **Evaluator separation:** Keep goal success criteria and expected model outcomes out of the player-facing interface. The current same-process Callable boundary is not a security boundary; a separate process or a carefully controlled evaluator interface is required before claiming strong blinding.

## Minimum data record

For each participant and trial, persist: initial snapshot ID; topology and parameter-set IDs; declared action vocabulary version; verbatim player goal; timestamp when goal was frozen; evaluator success predicate; pre-action forecasts and confidence; ordered actions, observations and model-result references; intervention/control assignment; achieved/not-achieved result; causal explanation; counterfactual response; hold-out result; post-trial value ratings and interview notes.

Do not use a raw count of reachable states as the primary success metric. Report machine-reachable options, player-understood options, player-executed options, transferred options, and valued options separately.

## Current feasibility and implementation gate

The current prototype cannot run this protocol as written:
- The player cannot author or save a goal.
- The action vocabulary does not support arbitrary construction; topology change is a single authored toggle.
- There is no participant/trial persistence or evaluator-only result store.
- The current model is deterministic and small; a successful transfer result would apply only to its tested model family.
- No human participant study has been conducted.

Before implementing a full study, add only the smallest capability needed for a pilot: a free-text goal capture with an evaluator-defined observable predicate, plus a trace record that binds the goal to the exact pre-attempt world snapshot. Do **not** add arbitrary AI-generated mechanics as a shortcut. First determine whether the existing generic operations can support multiple genuinely different player goals. If not, record that negative result and revise the action vocabulary deliberately.

## Decision criteria

Proceed to a human pilot only when:
1. At least two materially different goals can be stated without a developer-supplied menu.
2. Each goal can be evaluated by observable state conditions rather than subjective evaluator interpretation alone.
3. No goal-specific recipe is present in the resolver/model.
4. A negative control and prerequisite-removal counterfactual distinguish causal success from coincidence.
5. A held-out topology can be created without changing the underlying causal rule.

If these conditions cannot be met with the current action vocabulary, the correct conclusion is that the current prototype is still a constrained puzzle substrate, not evidence of a new player experience.

## Sources and scope

- Brändle et al., *Empowerment contributes to exploration behaviour in a creative video game* (Nature Human Behaviour, 2023): https://www.nature.com/articles/s41562-023-01661-2
- Peng et al., *Player-Driven Emergence in LLM-Driven Game Narrative* (IEEE CoG 2024): https://www.microsoft.com/en-us/research/publication/player-driven-emergence-in-llm-driven-game-narrative/
- Kao et al., *How does Juicy Game Feedback Motivate?* (CHI 2024): https://doi.org/10.1145/3613904.3642656

This protocol is a design synthesis, not a validated measurement instrument. The cited studies use different games, populations, and constructs; they do not validate this protocol or prove that this prototype is novel.
