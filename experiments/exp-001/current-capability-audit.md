# Capability audit — current player action vocabulary (2026-12-19)

## Status
Repository inspection and design audit only. No gameplay code changed and no human playtest was performed.

## Question
Can the current Listening Span action vocabulary support at least two materially different player-authored goals, with objective success predicates and prerequisite-removal counterfactuals, without adding goal-specific recipes?

## Verified current capabilities
The current prototype README describes:
- player-triggered strike at a metal source;
- a frequency control;
- qualitative responses at the metal source, connected cable, hanging weight, and disconnected wooden panel;
- a single authored cable-to-weight edge toggle and reset;
- pre-strike qualitative forecasts and comparison with observations;
- in-memory session traces only, with no persistence or replay.

The prototype README explicitly says the graph, object properties, coupling, source, strike amplitude and observation threshold are authored constants; the player cannot yet alter arbitrary connections or object properties.

## Candidate-goal audit
| Candidate goal | Observable predicate | Current action sequence | Assessment |
|---|---|---|---|
| Make the hanging weight respond to a strike | weight response category is above none after a strike | enable the one cable-to-weight edge; choose an input frequency; strike | Mechanically representable, but it is the single authored path |
| Keep the metal source responsive while preventing the hanging weight from responding | metal source response is above none and weight response is none for the same strike | disable the same cable-to-weight edge; strike | Mechanically representable, but is merely the inverse state of the same one-edge toggle |
| Route a detectable signal to a different target while leaving another target unaffected | selected target responds; non-target remains below threshold | requires selecting/creating a different path or target connection | Not expressible with the current action vocabulary |
| Build a reusable signal route for a later, separately chosen purpose | route persists and supports a second distinct task | requires arbitrary connection construction and a second task-relevant interaction | Not expressible |

## Finding
The first two goals are technically distinguishable by their success predicates, but they are not materially different demonstrations of player-authored affordance: both exercise one developer-authored binary edge. The latter two cannot be expressed. Therefore the current prototype fails the protocol's meaningful-goal diversity gate.

This is a negative feasibility result, not evidence that the intended experience is impossible. It establishes that adding a free-text goal field alone would collect aspirations that the world cannot support.

## Alternatives considered
1. Add free-text goal capture only — rejected as the next implementation. It records intent but cannot increase what the player can do.
2. Add more authored edge toggles or target-specific actions — rejected. This would expand the puzzle's fixed recipe list.
3. Add unrestricted arbitrary object/property editing — rejected for now. It risks turning the prototype into a generic editor and can bypass discovery by directly setting outcomes.
4. Add one constrained, generic topology operation — selected for the next design iteration: connect(source, target) and disconnect(edge) for any two compatible exposed nodes, subject to generic constraints (no self-edge, no duplicate edge, stable edge identity, and a declared connection capacity if needed). No object-pair-specific effects or target-specific recipes should be added.

## Proposed next experiment (not implemented)
Before coding, define and test a tiny topology with at least three candidate targets and a shared source. Give players only generic connect/disconnect/strike/observe operations. Hide the held-out target's internal response parameters. Ask participants to author a goal such as selective signal delivery, then a second goal that reuses the constructed route for a different downstream purpose. The evaluator must freeze an observable predicate before the attempt without suggesting a solution.

Controls:
- baseline: no connection to the chosen target;
- negative control: connect an unrelated target;
- counterfactual: remove the player-identified necessary edge;
- hold-out: change target parameters or topology while keeping the propagation law fixed;
- recipe audit: ensure no target-specific connection or goal mapping exists in code, data, or scenario text.

The operation should be generic, but its consequences must remain discoverable through observation. A player must not be able to directly set vibration response or hidden parameters.

## Decision gate
Implement the generic topology operation only after the exact node/edge schema and generic compatibility constraints are specified. Then add deterministic tests for edge creation/removal, invalid/self/duplicate connections, persistence, and counterfactual removal. Run a scripted capability test proving two goals use distinct graph structures rather than the same boolean toggle. Only then add goal capture and trace persistence.

## Limitations
- The audit is based on the current README and design documents, not a new source-code execution or manual play session.
- The existing deterministic vibration model is a simplified signal model, not a full wave simulation.
- Goal authorship does not establish novelty; comparison with existing sandbox and creative games remains necessary.
- No human evidence exists for curiosity, agency, ownership, or enjoyment.

## Sources checked
- Project prototype README: https://github.com/airanpaku-commits/main/blob/main/prototypes/exp-001-godot/README.md
- Player-authored goal protocol: https://github.com/airanpaku-commits/main/blob/main/experiments/exp-001/player-authored-goal-protocol.md
- Davidson et al., Goals as reward-producing programs, Nature Machine Intelligence, published 2025-02-21: https://www.nature.com/articles/s42256-025-00981-4
- Collins et al., People use fast and flat simulation to reason about new games, Nature, published 2026-07-15: https://www.nature.com/articles/s41586-026-10722-1
- Chen et al., CausalGame: Benchmarking Causal Thinking of LLM Agents in Games, ICML 2026 / PMLR 306: https://proceedings.mlr.press/v306/chen26l.html

The papers provide adjacent concepts and methods; none validates this prototype or its novelty. This review used public article/abstract pages and did not reproduce their studies.