# Player empowerment, affordance expansion, and agency measurement (2026-12-19)

## Research question
What should count as a player-created possibility, and how can it be distinguished from discovering another authored recipe?

## Sources inspected
- [Empowerment contributes to exploration behaviour in a creative video game](https://pubmed.ncbi.nlm.nih.gov/37488401/). Study of 29,493 players in Little Alchemy 2; the abstract reports that players seek not only successful outcomes but objects that empower them to create more objects. The reported empowerment drive was absent in a variant without recognizable semantics.
- [What We Talk About When We Talk About Agency: A Systematic Review of Agency in Video Games](https://hcirxiv.org/2026.pacm-chiplay.34/). Review of 79 peer-reviewed full-text articles; the abstract reports substantial variation in definitions and limited validated game-specific scales.
- [People use fast and flat simulation to reason about new games](https://www.nature.com/articles/s41586-026-10722-1). Published 15 July 2026; studies novice reasoning across 121 two-player strategic games with over 1,000 participants.

These are literature findings, not results from our prototype. We inspected the abstracts/search-indexed records; we did not reproduce the studies or perform a full systematic review.

## Findings and implications
1. A useful player-created possibility may be valuable because it expands what the player can do next, not merely because it produces a new item or one successful outcome.
2. Semantic recognizability matters: a formally valid but opaque interaction may not support exploration or perceived empowerment.
3. Agency should not be reduced to a single satisfaction score. Definitions and measurement vary across game studies; behavioral traces and player explanations should accompany subjective reports.
4. The project must compare against creative combination games such as Little Alchemy 2, not only physics puzzle games. Discovering a new combination or recipe is not sufficient evidence of a fundamentally new experience.

## Revised operational distinction
For this project, record a candidate player-authored affordance only when:
- the use/goal was not in the task prompt or authored affordance inventory;
- the player can state what capability it provides;
- the capability is persistent and can be invoked again;
- it enables at least one materially new subsequent action or goal;
- the player can predict a relevant consequence before trying it;
- a counterexample or boundary condition can be demonstrated.

Count capability expansion separately from recipe novelty. A new combination that merely yields another catalogued object is not automatically a new affordance.

## New measures to add
- **Capability delta:** actions/goals possible before versus after the player-created use.
- **Future option value:** whether the new capability enables additional player-selected experiments or goals.
- **Semantic legibility:** whether the player can explain what the new capability means and when it applies.
- **Persistence and reproducibility:** whether it survives reset/replay conditions as specified and can be invoked again.
- **Player-authored intent:** whether the player can articulate the use independently of hints or evaluator labels.

Do not collapse these into one score. Report individual measures and qualitative examples.

## Alternatives considered
- Count the number of successful interactions: rejected; favors combinatorial recipe accumulation.
- Use only a post-play agency questionnaire: rejected; current agency literature has inconsistent definitions and limited validated scales.
- Measure persistent capability expansion plus prediction, transfer and player explanation: selected as a stronger, falsifiable operationalization.

## Limitations
- The Little Alchemy 2 study concerns a specific creative combination game and does not establish that its mechanism generalizes to physics-based environments.
- A rise in possible actions does not necessarily improve enjoyment; too many options may create cognitive overload or aimlessness.
- Capability delta depends on how the action space is represented. Any inventory of authored affordances may be incomplete.
- No human study has yet been conducted in this project.

## Decision
Retain The Listening Span as a controlled testbed, but revise its success criterion: a player-created use must expand a meaningful future capability, not simply open the intended gate or produce a new state. Next, connect the strike action to a replayable trace, then add a capability-delta evaluation over a small held-out arrangement.
