# Diegetic topology interaction — design gate (2026-12-20)

## Status
Design proposal only. No scene, interaction code, or human playtest has been added. The isolated `TopologyGraph` remains disconnected from the player-facing scene.

## Question
How can a player create and remove a generic connection by interacting with objects in the world, without being shown a developer-facing graph editor or a list of goal-specific recipes?

## Research basis
- Todd et al., “Novel Goal Creation and Evaluation in Open-Ended Games” (2025): studies human-generated goals in Minecraft and operationalizes goal familiarity, concreteness, and complexity, including programmatic representations of goals. https://escholarship.org/uc/item/02p8r395
- Davidson et al., “Goals as reward-producing programs,” Nature Machine Intelligence (published 2025-02-21): represents playful goals as compositional executable programs, allowing goal semantics and scoring to be evaluated separately from natural-language descriptions. https://www.nature.com/articles/s42256-025-00981-4
- Collins et al., “People use fast and flat simulation to reason about new games,” Nature (published 2026-07-15): studies over 1,000 participants across 121 unfamiliar games and models novice reasoning using shallow, goal-directed mental simulation. https://www.nature.com/articles/s41586-026-10722-1

These studies inform measurement and legibility, not the novelty or enjoyment of this prototype. The Minecraft study is especially relevant because it treats goal generation as a human behavior with measurable properties, rather than assuming that more available actions automatically produce better goals.

## Hypothesis
A tangible action—pick up a loose cable end and attach it to a visible contact on another object—may make topology construction understandable without exposing node IDs, port types, edge IDs, or an abstract graph editor. Players should infer compatibility from consistent in-world cues and from the consequences of valid and invalid attempts.

This is a hypothesis, not an established usability result.

## Proposed interaction loop
1. The player approaches an object and can inspect or strike it.
2. A cable with one free end can be picked up.
3. While holding the free end, candidate contact areas on nearby objects show a subtle affordance only when the player is close enough to test them; do not label them with technical port types.
4. The player releases the end on a contact area.
5. A compatible connection is created using the existing generic graph operation. The graph allocates the edge ID internally.
6. An incompatible attempt leaves the graph unchanged and gives a world-consistent cue (for example, the end slips away or produces a short dull response). The cue must not reveal a hidden answer or mention port types.
7. The player can detach the cable by physically pulling the end away; the runtime resolves this to `disconnect_edge(edge_id)`.

The player should never choose source/target node IDs from menus. The graph API remains the authoritative validator. No special-case branch may inspect a target object name or a goal label.

## Alternatives considered
1. **Node/edge graph editor:** rejected for the player-facing prototype. It exposes implementation structure and turns play into editing a diagram.
2. **Target-specific connection buttons:** rejected. They encode each object pair as a pre-authored recipe.
3. **Free cable-end manipulation with generic compatibility feedback:** selected as the smallest diegetic interaction that maps naturally to connect/disconnect.
4. **AI-generated connection rules or free-text goals:** deferred. Neither is needed to test whether the player can perceive and use the current generic affordance.

## Interaction-level test plan
Before human testing, add deterministic interaction-controller tests:
- Picking up a free cable end does not change topology or vibration output.
- Releasing on a compatible contact creates exactly one graph edge and increments graph revision once.
- Releasing on an incompatible contact creates no edge and does not increment graph revision.
- Pulling a connected cable end removes exactly the selected edge; unrelated edges and stable IDs remain unchanged.
- Repeating a completed attachment does not create a duplicate edge.
- Invalid attempts do not alter hidden mass, stiffness, damping, coupling, or detection threshold.
- The same controller behavior applies to all compatible object instances; no object-name or goal-name branches.
- A snapshot before and after each action supports deterministic replay.

## Human pilot: cue legibility vs explicit instruction
After the interaction controller exists, compare two small conditions with the same world and action vocabulary:
- **Cue-only:** visual/physical contact affordances and consequence feedback; no written explanation of compatibility.
- **Explicit-instruction control:** a short instruction explains that some contact surfaces can be joined; no object-pair recipe is given.

Measure separately:
- time to first valid attachment;
- valid/invalid attempts and recovery after failure;
- player's prediction before striking after a topology change;
- ability to explain the compatibility cue;
- ability to apply the inferred constraint to an unfamiliar object arrangement;
- player-authored goal concreteness, familiarity, and complexity;
- whether the player voluntarily creates a second use not requested by the task;
- subjective agency, curiosity, frustration and enjoyment.

Do not infer discovery from task completion. A participant may follow visible affordances without understanding why they work. Require an explanation and a held-out arrangement for evidence of reusable understanding. This small pilot would be formative, not a powered study or proof of novelty.

## Anti-recipe audit
Before claiming generic behavior:
- Search code and scene data for object-name and goal-name conditionals.
- Confirm all valid attachment requests pass through one generic compatibility validator.
- Confirm the controller maps physical interaction to node/edge identities but does not decide vibration outcomes.
- Confirm feedback is based on generic validation/result categories, not per-target authored messages.
- Document every authored cue and prior knowledge given to the player.

## Current limitations and unresolved questions
- The current scene is a Control-based panel, not a spatial room with physical objects. A true drag/attach interaction requires a new world presentation layer.
- The existing graph's exact port-type equality is coarse and invisible to the player. It may be too arbitrary; a physically interpretable compatibility relation may be needed.
- The cable is currently modeled as one directed edge. Real cable attachment may be bidirectional; direction must be justified by the modeled mechanism rather than chosen for convenience.
- Capacity 2 and fixed coupling remain provisional modeling assumptions.
- The vibration model is a strongest-path approximation, not a full wave simulation.
- No player has tried the interaction. No usability, causal understanding, transfer, novelty, agency, or enjoyment claim is justified.

## Decision and next step
Do not add more graph operations, AI, or goal-generation UI. First create a small spatial presentation of the existing four objects and one cable, then implement the cable-end interaction controller as a thin adapter over `TopologyGraph`. Keep the current two-goal tests as engine-level capability tests and add interaction-level tests before running a human pilot.



## Reciprocity design correction (2026-12-20)

The proposed loose-cable attachment must not map to a one-way signal edge unless the cable contains an explicit directional mechanism. Current `TopologyGraph` and `VibrationModel` are directed, so a strike at the nominal target cannot propagate back through the same edge. That behavior is not explained by the ordinary passive cable fiction.

Before implementing the interaction controller, adopt one undirected physical connection with a stable edge ID and symmetric traversal. A future directional coupler must be a distinct, discoverable component with an explicit model property. See [reciprocity audit](reciprocity-audit.md).

This supersedes the earlier assumption that the player action can directly map to `connect(source, target)`. The interaction should map to attaching two physical endpoints; the model, not the player's arbitrary choice of source/target order, determines propagation.
