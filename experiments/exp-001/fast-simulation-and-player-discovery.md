# Session 37 research note — fast simulation and player-authored possibilities (2026-12-20)

## Question
Does a structured receiver-forecast task actually test the intended experience, or does it turn the prototype into a conventional prediction quiz?

## New evidence checked
- Collins et al., “People use fast and flat simulation to reason about new games,” published online 2026-07-15, Nature. The authors report studies with more than 1,000 participants and 121 mostly unfamiliar two-player board games. Their account proposes that novices use bounded, shallow goal-directed probabilistic simulation to act in and evaluate unfamiliar games, including judgments before playing. Article: https://www.nature.com/articles/s41586-026-10722-1
- Lee, Heo & Lee, “Controlling human causal inference through in silico task design,” Cell Reports 43(2), published 2024-02-27. The authors report a task-control framework and experiments with 126 participants; task design influenced causal-learning performance and efficiency. https://pubmed.ncbi.nlm.nih.gov/38295800/
- Chen et al., CausalGame, ICML 2026. Authors report 14 interactive settings with confounding, selection bias and noisy measurements; 29 frontier LLM agents struggled to recover required causal relationships. https://proceedings.mlr.press/v306/chen26l.html

These are external published findings, not replications and not evidence about this prototype. The Nature study is especially relevant to the human-facing question; CausalGame concerns LLM evaluation and should not dictate player UX.

## Critical reassessment
The previous proposed harness starts with explicit probability forecasts and Brier scoring. This is useful instrumentation but risks teaching the participant to behave like an evaluator. It can measure calibrated prediction while missing the core ambition: a player spontaneously notices and uses possibilities that the designer did not prescribe.

The prototype currently has authored objects, a deterministic heuristic vibration model, and a constrained cable intervention. Even if a participant predicts the receiver correctly, this would not establish an unprecedented experience or self-directed affordance discovery.

## Decision
Use a two-layer evaluation rather than replacing prediction metrics:
1. **Unprompted first-contact phase:** before showing a task goal or forecast UI, let a participant inspect the scene and state/try what they think can be done. Record first action, hypotheses, attempted actions, self-generated goals, and whether they discover an actionable affordance without instruction.
2. **Intervention-prediction phase:** only after initial free exploration, collect receiver-level categorical probability forecasts before revealing each outcome; compare matched one-variable interventions, negative controls and a hold-out topology. Use a proper score such as multiclass Brier score and report calibration separately.
3. **Transfer/agency phase:** provide a new topology without a prescribed solution. Measure whether the participant reuses a discovered principle to create a new useful connection or goal. Record perceived agency and enjoyment separately; neither is inferred from task success.

Randomize or counterbalance scenario order. Do not expose answer keys, hidden physical parameters or treatment labels before the participant commits a forecast. Keep an untouched baseline and replayable event log.

## Alternatives considered
- Forecast-only experiment: retained as a technical subtest, rejected as the whole player study because it is too evaluator-shaped.
- Fully open sandbox immediately: rejected for the first study because action space and observations would be difficult to compare and debug.
- Two-layer staged study: selected. It preserves measurable causal prediction while allowing spontaneous, goal-free discovery to be observed first.

## Falsifiable questions
- Do participants attempt interactions not named in the instructions?
- Can they predict the effect of a change they themselves propose?
- Does a principle learned on the first topology transfer to a structurally different one?
- Does the prototype enable useful actions/goals participants could not initially articulate?
- Does added freedom increase perceived agency/exploration, or merely confusion and frustration?

A negative result (participants only follow obvious cues, or transfer fails) should trigger a redesign of the experience, not an AI layer.

## Implementation decision
No runtime code changed in this session. Before building a large harness, add a minimal event recorder that captures free-form action/hypothesis entries and timestamps, then a separate forecast record that must be committed before the simulation action. Keep forecast scoring evaluator-side. Next engineering gate: tests proving event order, forecast immutability after outcome, matched baseline identity, and hold-out topology separation.

## Limitations
The literature uses different tasks and settings. The Nature paper studies strategic board games, not physical affordance discovery; the Cell Reports study concerns task design for causal inference, not game enjoyment. Neither establishes that this prototype can produce novel player experiences. No participant testing has occurred.
