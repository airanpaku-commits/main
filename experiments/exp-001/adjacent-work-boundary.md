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

## Session 79 — Narrowing the novelty claim and defining a transfer probe (2026-12-22)

### New adjacent evidence
Balcı, Iacovides and Kirman, *Player Discretion is Advised: Designing for Rule-Changing Play*, CHI 2026 (published 2026-04-17), studies a multiplayer game in which players invent personal play-practices by changing rules and parameters. Its design themes include opening digital rules/parameters, surfacing internal rules, and leaving room for internal goals. This directly overlaps with player authorship and rule-changing; those are not novelty claims for this project. The abstract does not establish whether the work studies player rewiring of a physical causal substrate or transfer to a held-out topology. DOI: https://doi.org/10.1145/3772318.3791736 ; manuscript: https://eprints.whiterose.ac.uk/id/eprint/239538/1/Player_Discretion_is_Advised_Balci_et_al._2026_.pdf

### Comparative boundary (abstract-level; not a systematic review)
| Dimension | Player Discretion is Advised | Experiment 001 target |
|---|---|---|
| Player authorship | Personal play-practices through rule/parameter changes | Directly changing causal connectivity through spatial endpoint actions |
| Rule visibility | Internal rules/parameters surfaced as a design concern | Consequences observable; compatibility/capacity remain graph-authoritative |
| Player goal | Space for self-defined play goals | Discover a causal affordance and reuse it in a held-out arrangement |
| Transfer | Not established by the abstract reviewed here | Explicitly measured on a structurally different topology |
| Claim status | Published adjacent precedent | Distinctiveness is a hypothesis requiring full-paper comparison and broader review |

Do not claim novelty for rule-changing play, player authorship, emergent play, or games with changing rules. A narrower candidate is the conjunction of spatial manipulation of an explicit causal network, immediate observable propagation, and unaided transfer to an unshown topology. Even this conjunction is not proven unprecedented.

### Decision
Do not add AI generation or more mechanics. First test whether players infer and transfer a causal relation from one topology to another.

### Proposed pilot protocol (design only; no participants yet)
1. Give a participant neutral exploration of topology A. Do not explain compatibility rules or provide a goal recipe.
2. Ask them to make a source influence a designated receiver using endpoint manipulation. Capture actions and explanation only with explicit consent.
3. Present topology B with a different spatial layout and component identities but the same underlying relational affordance. Do not demonstrate the solution.
4. Ask for a prediction before the first intervention, then allow attempts. Record transfer success, interventions to first valid transfer, time, and causal specificity of explanation.
5. Ask whether they felt they changed system behavior or merely found a hidden intended solution; collect open-ended agency/frustration feedback.
6. Debrief that compatibility, port capacity, coupling and fixture physics are authored prototype rules, not laws of nature.

A suggested 5–8 person pilot is formative qualitative work only, not statistical proof. Report failures and divergent strategies. No participant data is collected in this session.

### Falsification and controls
- Repeating a memorized gesture without adapting to changed orientation/roles is not causal transfer.
- Success only after explicit instruction does not support unaided discovery.
- Inability to tell why a connection is rejected suggests inadequate legibility.
- Describing the interaction as editing a puzzle's hidden answer weakens the agency hypothesis.
- A follow-up should contrast an isomorphic held-out graph with a non-isomorphic graph; do not conflate generalization with visual relocation.

### Exact work and verification
Inspected current HEAD dddc2eba243355f22877584d822884e7b9f2efd7; its diff adds this adjacent-work note only. Run #204 verifies runtime/test SHA fb4cbef233c42a0b78f3b49a33fa7fe009534ae7: job 157389064538, all eight steps succeeded, decoded Godot 4.4.1 log 378 passed / 0 failed. Preview selection, clearing and Escape cancellation without graph mutation are explicit PASS lines. https://github.com/airanpaku-commits/main/actions/runs/50981075057

Run #204 predates current documentation HEAD. No runtime code changed and no new tests ran in Session 79. Current HEAD is not claimed CI-verified.

### Limitations and unresolved questions
This is one directly adjacent paper, not a systematic review across sandbox, construction, immersive sim, programming games, tabletop and interactive art. The full paper must be reviewed for exact mechanics and transfer tasks. The proposed task is not implemented or validated for difficulty. No evidence supports novelty, agency, causal understanding, transfer or enjoyment.

### Next step
Read the full CHI paper and adjacent causal-discovery/mechanic-learning and sandbox/construction literature; then implement a held-out topology with pre-intervention prediction capture. Recruit a small voluntary pilot only after end-to-end task, consent and data handling are explicit.

### Full-paper inspection addendum (2026-12-22)
The accepted manuscript was opened and inspected beyond the abstract. The artifact is a local-multiplayer 2D competitive platformer-shooter. It foregrounds a rule deck and a House Rules notepad; players alter encoded parameters between rounds (examples include player size, speed, quantity and gravity) and can write internal/social rules. The paper reports seven playtest occasions with seven pairs (14 PhD-student participants), with semi-structured interviews after five sessions. The authors explicitly state they did not systematically analyze player behavior/attitudes; playtests primarily supported reflective design iteration. This confirms strong overlap with rule/parameter authorship and internal-rule negotiation, while the inspected description centers parameter/rule-deck changes rather than graph endpoint rewiring. The full paper's searchable text contains no occurrence of “transfer”; that absence is not proof that no analogous transfer behavior occurred. Do not overstate the distinction. Source: https://eprints.whiterose.ac.uk/id/eprint/239538/1/Player_Discretion_is_Advised_Balci_et_al._2026_.pdf (see sections 3 and 3.1; published CHI 2026, 2026-04-17).


### Causal-mechanic learning and counterfactual testbeds (2026-12-22)
*Multiverse Mechanica: A Testbed for Learning Game Mechanics via Counterfactual Worlds* (Cannizzaro et al., ICLR conference paper) formalizes mechanics using causal graphs and observation/intervention/counterfactual reasoning. Its playable fantasy-combat testbed exposes ground-truth DAGs and generates parallel-world contrasts to evaluate generative-model mechanic learning. This is a strong precedent for causal mechanic formalization and counterfactual game data; causal graphs and counterfactual mechanics are not novel claims. Its stated evaluation target is model mechanic-learning, not a human study of spatial endpoint rewiring or unaided human transfer. This is a scope distinction, not evidence that no human analogue exists.

The remaining candidate is a human-facing sequence: spatial intervention on an explicit causal substrate → perceptible consequence → adaptation to a non-isomorphic held-out topology without a demonstrated solution. No claim of unprecedentedness is justified. Full paper: https://openreview.net/pdf/d9b7c8ebcf5977d2594f046f8290013a319c9ef5.pdf (sections 1–4). Code: https://github.com/ricardocannizzaro/multiverse-mechanica. Institutional metadata says ICLR 2026 while the manuscript labels ICLR 2025; resolve before formal citation.

Decision: do not add AI generation. Implement a non-isomorphic transfer task and pre-intervention prediction capture, then test with humans.


### DiG-bench comparison refresh — 2026-12-24

[DiG-bench: Discovery in Games](https://arxiv.org/abs/2608.12593), dated 2026-08-12, is direct and substantial overlap with the broad proposition that players/agents discover unknown game rules by experimentation. It comprises 70 interactive games with unknown transformation rules and win conditions; 21 are public and 49 private; the authors report that every game was solved by at least one human on first attempt. The [public repository](https://github.com/discos-research/dig-bench) exposes the benchmark/harness.

This evidence weakens any novelty claim framed as “games where rules are discovered by experimentation.” It does not establish equivalence with this prototype's proposed human experience: embodied spatial endpoint rewiring, qualitative physical feedback, and transfer of an inferred relation to a non-isomorphic topology. That distinction remains a candidate scope difference only; no comparative user study has been performed. DiG-bench's human solvability also cautions against treating human discoverability as automatic evidence of meaningful novelty.

Decision: future work should measure the quality of the human experience (causal explanation, informative interventions, unaided structural transfer, agency and enjoyment), not merely hidden-rule task completion. No claim of unprecedentedness is justified. See [Session 129](../../devlog/2026-12-24-session-129.md).
