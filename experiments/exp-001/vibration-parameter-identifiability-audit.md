# Vibration parameter identifiability audit (2026-12-20)

## Question
Can the current qualitative vibration observations identify the authored mass, stiffness, damping and connection-coupling values well enough to support player learning and reliable prediction?

## Hypothesis
No. The current model maps multiple distinct parameter combinations to exactly the same response. Some parameters are structurally unobservable in particular positions in the graph. A player could learn an equivalence class of outcomes, but the prototype must not imply that one hidden material parameter has been uniquely discovered.

## Verified model semantics
Source: `prototypes/exp-001-godot/scripts/vibration_model.gd`.
- Natural frequency is `sqrt(stiffness / mass) / (2 * PI)`; therefore mass and stiffness enter the response only through their ratio.
- Target-node response is `1 / (1 + damping + 4 * relative_detuning^2)`.
- Each traversed edge multiplies the current amplitude by edge coupling and the target-node response.
- The source starts with the input amplitude; its own mass, stiffness and damping are not applied at the initial strike.
- At resonance, one-hop gain is `coupling / (1 + damping)`.
- The graph retains only the strongest amplitude found per node; it does not sum paths, model phase or interference.

## Exact counterexamples
1. Same natural frequency: (mass=1, stiffness=39.4784, damping=0.2) and (mass=4, stiffness=157.9136, damping=0.2) have the same stiffness/mass ratio and therefore identical response at every input frequency in this model.
2. Coupling/damping confounding at resonance: (coupling=0.8, damping=0.6) and (coupling=0.5, damping=0.0) both yield gain 0.5.
3. Source-node parameters: changing only the struck source's mass, stiffness and damping leaves the first-hop result unchanged because the model applies target response only while traversing an edge.

These are structural non-identifiability properties of the current equation and propagation algorithm, not numerical noise.

## Alternatives considered
- Replace the heuristic immediately with a standard SDOF transfer function: rejected for now. The existing model is an attenuation-only graph signal. A physical transfer function requires explicit input/output quantities, units, phase, boundary conditions and a compatible multi-node/edge dynamic formulation.
- Add more hidden parameters or tune fixtures until they look realistic: rejected because this would worsen identifiability without improving evidence.
- Treat qualitative feedback as proof of material discovery: rejected because multiple parameter sets are observationally equivalent.
- Explicitly test and document equivalence classes, then define a player-facing prediction target: selected as the next smallest falsifiable step.

## Exact experiment/test change
Added `_test_vibration_model_parameter_identifiability_limits()` to the Godot domain test runner. It asserts:
- scaled mass/stiffness pairs with the same ratio produce equal outputs;
- coupling/damping pairs can produce equal resonant outputs;
- changing only source-node physical parameters does not change the first-hop output.

Test commit: `ed9a2c8a49de7d63a6851db5e66531fe764b92d1`.
A commit-scoped Actions lookup immediately after push returned no run. Therefore these new assertions are **pending CI verification**. The prior Run #94 is not evidence for this test commit.

## Research context
- Todd et al. (2025), *Novel Goal Creation and Evaluation in Open-Ended Games*: goal familiarity, concreteness and complexity affect how players engage with open-ended goals. https://escholarship.org/uc/item/02p8r395
- Lankes, Wallner & Kocur (CHI PLAY 2026), *Tuning the Trail*: denser player traces supported goal-directed navigation but could constrain free exploration; the effect depended on task context. https://hcirxiv.org/2026.pacm-chiplay.41/
- Brändle et al. (2023), *Empowerment contributes to exploration behaviour in a creative video game*: players' exploratory behavior in Little Alchemy 2 was associated with creating options that enabled further creation; recognizable semantics mattered. https://www.nature.com/articles/s41562-023-01661-2

These studies inform evaluation design, not proof that this prototype produces the same effects.

## Decision and rationale
Do not expose mass/stiffness/damping numbers or claim that a player has identified them. First decide what the player is expected to predict: a qualitative receiver response under a chosen intervention, not the hidden parameter tuple. Separate model identifiability from gameplay value. A later player study should compare prediction accuracy, confidence calibration, transfer to a changed topology, and whether discovering a new usable connection creates additional meaningful options. Avoid over-scaffolding with exact recipes because cues may help goal-directed tasks while constraining open exploration.

## Limitations and unresolved questions
- The current response is a heuristic, not a calibrated mechanical solver.
- Qualitative thresholds discard additional information.
- Strongest-path selection hides additive path effects and interference.
- There is no measured material dataset, human playtest, player-created connection in the scene, or evidence of fun/agency/transfer.
- It remains unresolved whether the best player-facing abstraction is "signal strength", "detectability", or a physical quantity. Until defined, the model must remain explicitly heuristic.

## Next step
Verify CI for `ed9a2c8`. Then define a player-observable prediction contract and a minimal matched pair of worlds in which one intervention changes a receiver outcome while preserving an alternative explanation as a negative control. Only after this can the spatial cable interaction be judged against actual player inference rather than mere graph editing.


## CI verification correction — 2026-12-20

The identifiability test commit `ed9a2c8a49de7d63a6851db5e66531fe764b92d1` is covered by [Run #97](https://github.com/airanpaku-commits/main/actions/runs/50581421603). Job `test` and all workflow steps completed successfully; decoded logs confirm Godot 4.4.1 and **220 passed / 0 failed**, including the three identifiability assertions. This does not change the model's limitations or establish human learning.

## Player-facing objective decision
Treat qualitative prediction under intervention as the learning target, not unique recovery of hidden mass/stiffness/damping/coupling. The next experiment should elicit receiver-level forecasts before revealing outcomes, compare matched single-intervention variants and a negative control, then test transfer to a changed topology. Record confidence and evaluate forecast quality/calibration separately from human experience outcomes. This is a proposed protocol, not an implemented or playtested feature.
