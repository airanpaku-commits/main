# Adjacent-work boundary: player-authored mechanics and causal discovery (2026-12-22)

## Question
What is the defensible research distinction for Experiment 001, given current work on emergent game narratives and mechanic learning?

## Verified sources
- Ness et al., Multiverse Mechanica: A Testbed for Learning Game Mechanics via Counterfactual Worlds, ICLR 2026. It describes a playable testbed with authored ground-truth mechanics, causal DAG annotations, counterfactual consistency, and a proof-of-concept for training a model to learn mechanics. https://proceedings.iclr.cc/paper_files/paper/2026/hash/f9bc7653cf176075e88203d1e83e8c65-Abstract-Conference.html
- Peng et al., Player-Driven Emergence in LLM-Driven Game Narrative, IEEE Conference on Games 2024. It studies a text-adventure where LLM-driven NPC interactions can yield narrative nodes outside the initial narrative graph; the reported study involved 28 gamers. https://www.microsoft.com/en-us/research/publication/player-driven-emergence-in-llm-driven-game-narrative/

These are adjacent, not direct replications. The first targets mechanic-learning by models in a testbed whose ground-truth mechanics are authored. The second targets emergent narrative through NPC interaction, not player manipulation of a physical causal topology.

## Hypothesis (not established novelty)
A potentially distinct experience is not merely discovering hidden authored rules or asking a model to invent narrative. It is allowing a player to alter the causal substrate itself through legible physical actions, observe consequences immediately, and reuse the discovered affordance in a structurally different situation. The research target is player agency and transfer, not model accuracy.

This does not establish that such experiences are unprecedented. Related work may exist in construction, immersive sim, sandbox, programming and systemic games; a broader systematic review is still required before making novelty claims.

## Alternatives considered
1. Add an LLM to generate more interactions: rejected for now. It adds generation without establishing a new player experience and introduces cost, latency and validation concerns.
2. Expand the authored goal list: rejected. It risks measuring success against a larger fixed recipe set.
3. Build the smallest playable causal-topology slice: selected. It creates a concrete substrate on which player-authored interventions and transfer can later be tested.

## Decision and rationale
Prioritize an interactive spatial slice with one authoritative PortTopologyGraph. Rendered cable geometry and vibration observations must derive from the same immutable projection/revision. Explicit physical parameters remain authored fixtures and are disclosed as assumptions. The current strongest-path vibration heuristic is an interaction scaffold, not a physical simulator.

## Exact investigation
- Inspected main.gd, port_topology_graph.gd, cable_interaction_controller.gd, port_vibration_adapter.gd, vibration_experiment.gd, vibration_model.gd, main.tscn and test_runner.gd.
- Confirmed main scene is still a Control root and uses legacy TopologyGraph; the port graph/controller/adapter are not wired into player interaction.
- Confirmed adapter requires an exact physical parameter record for every projected port.
- Re-read the adjacent-work sources linked above.
- No runtime code changed and no local tests were run in this session.

## CI evidence
Run #181, https://github.com/airanpaku-commits/main/actions/runs/50891166668, tests SHA 990bc1e275d45f31d6c60ba1fabfa81ef9a6dd4e, not current HEAD 42afb6c5e76066cf0395239737f84a9046e64eb6. Job test and all listed steps succeeded; decoded log identifies Godot 4.4.1 and TEST SUMMARY: 362 passed, 0 failed. A malformed-JSON fixture emits a parser diagnostic and then passes its validation assertions. Commit-scoped push lookup for current HEAD returned no run. The connector did not expose repository-wide workflow-run enumeration, so #181 is the latest verified run inspected, not proven newest overall. No current-HEAD test result is claimed.

## Negative results and limitations
- The current playable scene still does not expose generic cable endpoint manipulation.
- Port-level physics parameters are fixture assumptions, not measured material properties.
- VibrationModel uses strongest-path propagation and a heuristic frequency response; it does not model phase, interference or time-domain wave dynamics.
- No human evidence exists for discovery, causal understanding, transfer, agency, novelty or enjoyment.
- This is an abstract/page-level adjacent-work scan, not a systematic literature review.

## Unresolved questions
- What minimal spatial manipulation makes causal consequences perceptible without a tutorial?
- Can a player discover and reuse an affordance in a topology not shown during initial exploration?
- Which observations support a causal explanation rather than trial-and-error association?
- How should physical fixture assumptions be communicated without making the experience feel like a hidden answer key?

## Next step
Implement an isolated spatial room using the port graph as the sole topology source. Add scene-level tests that compare graph revision, rendered attachment state and adapter projection. Then design a small holdout-transfer task and pilot it with people before making claims about novelty or value.
