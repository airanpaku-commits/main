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


## Minimal spatial slice — revised next implementation gate (2026-12-20)

The next prototype should be a small **2D** spatial scene, not a full physics sandbox. The existing experiment asks whether players can infer and deliberately change causal connectivity; adding realistic cable simulation, 3D navigation, sound synthesis or more object types would confound that question.

### Scene and interaction boundary
- Replace only the vibration panel's authored connect/disconnect button with a 2D room view; retain prediction, strike and trace instrumentation outside or beside the room during the formative prototype.
- Render the four existing components as simple readable objects and render the existing physical connections as lines. Do not add new object behaviors.
- Represent each connectable component with a reusable contact-area scene/script carrying an internal node ID and generic port category. Object display names must not determine compatibility.
- Represent the cable as a component with two physical ends. One end remains attached to the metal source; the free end follows a pointer/finger while held. Releasing over a contact area requests `TopologyGraph.connect_nodes(cable_node_id, target_node_id, WEIGHT_CABLE_COUPLING)`.
- Detaching the free end resolves the exact stored edge ID and calls `disconnect_edge(edge_id)`. Never infer the edge to remove from object names or current visual proximity.
- Keep input mapping thin: pointer-down near the free end begins a hold without graph mutation; pointer-up over a contact area attempts attachment; pointer-up elsewhere cancels with no graph mutation. Use the same controller contract for mouse and touch.

### Deterministic controller API to test before visuals
A small adapter should expose semantic operations such as `begin_hold(end_id)`, `release_on(port_id)`, and `detach(edge_id)`. It maps scene objects to generic graph IDs but does not implement compatibility, capacity, vibration response or goal logic.

Required tests: pickup does not mutate graph/revision; valid release creates one edge with the authored coupling; invalid release is atomic; duplicate release does not create another edge; capacity rejection leaves the graph unchanged; detachment removes only the selected edge; unrelated edges and coupling remain unchanged; cancel/release-away recovers to idle; repeated identical event sequences produce identical graph snapshots. A generic second target must work without a new controller branch.

### Why this scope
A drag interaction alone is not novel. It is a necessary bridge from a developer-only toggle to player-authored topology. The experience-level question remains whether players can discover a reusable causal relation and then create a meaningful new goal with it. The first human pilot must therefore include an unannounced second arrangement, player explanation and voluntary goal creation—not only successful cable attachment.

This is a revised design gate, not an implementation or playtest result. Keep the full physics simulation and AI deferred until evidence shows the current approximation prevents the intended inference.


## Session 64 — Interaction adapter boundary correction (2026-12-21)

The deterministic spatial controller must target `PortTopologyGraph`, not the simpler `TopologyGraph` node-edge API. A cable is a component with two distinct physical ports and a component-owned internal transfer link. Player attachment joins one exact cable port to one exact target port. Collapsing the cable into a single graph node loses endpoint identity and per-end capacity, and makes it unclear which end is being manipulated.

Verified in `port_topology_graph.gd`: `attach_ports(first_component_id, first_port_id, second_component_id, second_port_id, coupling)` validates component/port existence, compatibility class, per-port capacity, duplicate attachments and coupling range. On success it allocates a stable `connection_id` and increments revision once; rejected operations return without mutating attachments, identity counter or revision. `detach_attachment(connection_id)` removes only that attachment. `topology_projection()` retains component-internal links and external attachments separately, and `PortVibrationAdapter` consumes that projection.

### Corrected controller contract

- `begin_hold(component_id, port_id)`: records the selected physical endpoint only; no topology mutation.
- `release_on(target_component_id, target_port_id)`: delegates compatibility/capacity/duplicate validation to `PortTopologyGraph.attach_ports`; the controller must not duplicate those rules or branch on display names/goals.
- `cancel_hold()`: clears transient input state without changing graph revision.
- `detach(connection_id)`: calls `detach_attachment` with the exact identity selected from the visual attachment; never infer by proximity or endpoint order.
- The rendered cable body joins the two cable-owned endpoints. An external attachment line is keyed by the graph-returned connection ID. The cable's internal transfer link is not a player-created edge and cannot be removed by detaching an external end.

This supersedes the earlier generic example that treated the cable as one node passed to `TopologyGraph.connect_nodes`. The simpler graph remains useful for its isolated graph tests, but is not the authoritative representation for diegetic cable endpoints.

### Next deterministic tests

Test pickup/cancel non-mutation; successful release creates one external attachment and increments revision once; incompatible and occupied release are atomic; reversed endpoint order cannot duplicate; a second independent target works through the same controller; detaching one connection preserves the cable's internal link and unrelated attachments; repeated event sequences yield identical snapshots. The interaction controller must be a thin adapter, not a second topology engine.

No scene/controller implementation or human pilot was performed in Session 64. This is a design correction based on existing code and CI evidence, not a usability result.


## Session 66 — Safe movement of an attached cable end (2026-12-22)

The Session 65 controller covers holding a port, attaching to a new target, cancelling an unattached hold, and detaching by exact connection ID. It does not yet define a complete drag gesture for an already-attached cable end.

A naive pointer-down implementation that immediately calls `detach_attachment` is rejected: if the player releases over an incompatible target or cancels, the previously valid connection has already been lost. A detach-then-attach sequence also exposes an intermediate topology and advances revision twice.

### Required transactional contract before UI integration

- Pointer-down on an attached cable end records the exact existing connection identity and the moving endpoint; topology remains unchanged while held.
- Pointer-up on a compatible new target atomically replaces the selected attachment endpoint, validates capacity/compatibility/duplicate rules while excluding the attachment being moved, and advances graph revision once.
- Pointer-up on the original target or explicit cancel leaves the graph snapshot and revision unchanged.
- Pointer-up on an incompatible/occupied target rejects atomically and preserves the original attachment, identity counter and revision.
- The identity policy must be explicit. Preferred initial rule: preserve the connection ID because the same physical cable-end attachment is being repositioned; record the old/new endpoint pair in the operation result for traceability.
- Moving one cable end must preserve its component-owned internal transfer link and all unrelated external attachments.
- The same contract must work for any component/port IDs; no display-name or goal-name branches.

### Decision
Add and test an atomic graph-level move/reattach operation (or equivalent staged transaction) before connecting pointer/touch input. The renderer should only translate pointer geometry into exact component/port identities. The graph remains the sole authority for topology invariants. This is an implementation prerequisite, not a claim that the spatial interaction exists.

Session 66 made no runtime changes and ran no local tests. Run #167 remains the verified controller/test evidence: Godot 4.4.1, 332 passed / 0 failed. It does not test this new move contract.


## Session 67 — Preserve attached cable ends during movement (2026-12-22)

A connected cable end must not be detached on pointer-down. PortTopologyGraph.reattach_attachment now supports replacing the remote endpoint of one identified attachment in one graph mutation. The held component/port must match one endpoint of the selected connection; the replacement target is checked for component existence, compatibility, remaining capacity and duplicate physical attachment while the old connection is excluded. Success preserves connection ID and coupling, returns the previous attachment, and increments revision once. Rejection leaves the complete topology snapshot unchanged. CableInteractionController.reattach_on provides the input-adapter entry point.

The deterministic controller test now exercises an incompatible attempted move followed by a compatible move, stable identity, exact revision behavior, internal cable continuity and an unrelated second attachment. This is not yet a diegetic interaction: no 2D scene, pointer/touch wiring, hit testing, feedback cues or human evaluation exist. The code/test commit 78b2a01 has no matching Actions run or status visible in this check; the earlier Run #167 (332/0) predates this implementation and cannot validate it.


### Session 67 verified CI result

Run #173 verifies the atomic reattachment implementation and tests at commit 78b2a019ace0a303900b88edcc3a3b6b39234046. All workflow job steps succeeded; decoded Godot 4.4.1 output reports **342 passed / 0 failed** and explicitly logs the reattachment assertions. [Run #173](https://github.com/airanpaku-commits/main/actions/runs/50857379174). This remains model/controller-level evidence only, not a spatial interaction or human-playtest result.


### Session 67 refinement and CI

Same-target reattachment is idempotent and does not increment revision. Wrong held-end identity and destination capacity exhaustion are rejected while preserving the old connection. Run #177 verifies code/test commit b4211ac771367b1d20ea0240792832daaf261267; all steps succeeded and decoded Godot 4.4.1 output reports **348 passed / 0 failed**. [Run #177](https://github.com/airanpaku-commits/main/actions/runs/50857803349). No spatial or human-playtest claim follows from these model/controller tests.
