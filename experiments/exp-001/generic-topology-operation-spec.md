# Generic topology operation specification (design gate)

## Status
Runtime prototype and deterministic unit tests added on 2026-12-20. [GitHub Actions Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814) verifies the code/test commit: job success, Godot 4.4.1, 160 passed / 0 failed in the decoded log. Later documentation commits are not part of that run. The operations are not connected to player input, and no human playtest has been run.

## Question
What is the smallest player-controlled structural operation that expands the Listening Span beyond its single authored edge toggle without becoming a general-purpose editor or encoding goal-specific recipes?

## Decision
Introduce only two generic graph operations:

- `connect(source_node_id, target_node_id)`
- `disconnect(edge_id)`

Edges are directed. The propagation model remains responsible for consequences; the topology operation only changes graph structure. It must not set amplitude, frequency response, damping, detection threshold, or any outcome property.

## Data contract

A node has a stable `node_id` and a declared `port_type`. A node is not a free-form property bag. Compatibility is determined by a generic port-type relation, not by object-pair or goal-specific conditions.

An edge has:
- stable `edge_id`, allocated by the world-state graph;
- `source_node_id`;
- `target_node_id`;
- direction (directed in this experiment).

The graph owns the edge identity. Disconnect references an existing edge ID; it does not identify an edge by a display name or object pair.

## Generic validation

Reject an operation if:
1. either node does not exist;
2. source and target are the same node;
3. port types are incompatible;
4. the exact directed edge already exists;
5. the source's outgoing or target's incoming capacity would be exceeded;
6. disconnect references an unknown edge.

For the first pilot, set each node's incoming and outgoing capacity to 2. This is a uniform model constraint, not a per-node recipe. Do not add automatic reciprocal edges. Keep graph changes atomic and revisioned; failed operations leave the graph and history state unchanged except for an explicit rejected-operation audit entry if the existing history contract supports it.

## Scripted capability fixture (must become executable tests)

Use one source S and three receivers A, B, C with identical compatible ports. Keep their response parameters fixed and hidden from the player. The same generic propagation law applies to every edge.

- Goal 1: deliver a detectable response to A while B and C remain undetected. Required graph: S→A.
- Goal 2: deliver detectable responses to A and C while B remains undetected. Required graph: S→A and S→C.

These goals are distinct by their observable predicates and graph structures. Goal 2 reuses the S→A edge and adds S→C; it does not invoke a special multi-target action. They are intentionally simple capability fixtures, not proof of novelty or fun.

For each goal, tests must:
- start from an identical empty-graph baseline;
- build the required topology using only connect/disconnect;
- strike once with identical source parameters;
- assert the target/non-target qualitative response predicates;
- remove one claimed necessary edge and rerun from the same baseline;
- assert that the relevant target predicate no longer holds;
- connect an unrelated receiver and assert it does not satisfy the goal;
- verify that edge identity remains stable across unrelated additions/removals;
- verify rejected self, duplicate, incompatible, capacity-exceeding and unknown-edge operations do not mutate the graph.

## Anti-recipe and anti-editor checks

- No branch may test for A, B, C, or a goal label.
- No operation may directly modify hidden receiver parameters or response values.
- The propagation model must not inspect a goal predicate.
- The same operation implementation and compatibility rule must serve all nodes.
- Search source, scene data and scenario text for target-specific edge recipes before calling the test generic.
- The test fixture is public and transparent; it is a regression test, not a blinded generalization benchmark.

## Alternatives considered

1. Keep the single toggle: safe but cannot express different topologies.
2. Add more target-specific toggles: rejected as recipe growth.
3. Permit arbitrary object/property editing: rejected because it bypasses discovery and turns the prototype into an editor.
4. Add generic connect/disconnect with generic constraints: selected as the smallest capability increase that can be tested with counterfactual removal.

## Risks and limitations

- A generic graph editor is not itself a new game experience; existing sandbox games already offer construction.
- Two scripted goals prove only mechanical expressivity, not player authorship, causal understanding, transfer, agency, or enjoyment.
- Identical receiver parameters may make the task too trivial. Parameter variation and held-out topologies belong in a later transfer test, not in the first correctness fixture.
- Capacity 2 is a provisional pilot constraint. It must be sensitivity-tested; it is not claimed to be physically grounded.
- Port compatibility is a modeling abstraction. The first pilot must explain it through discoverable world affordances rather than expose a developer-only editor UI.
- Human playtesting remains required before making any player-experience claim.

## Sources and verified project facts

- Current capability audit: `experiments/exp-001/current-capability-audit.md`.
- Player-authored goal protocol: `experiments/exp-001/player-authored-goal-protocol.md`.
- Prototype README documents one authored cable-to-weight toggle and no arbitrary connection construction.
- GitHub Actions REST workflow-run documentation: https://docs.github.com/en/rest/actions/workflow-runs

This specification is a design proposal. No implementation or CI result is implied.


## Implementation update — 2026-12-20

Added `TopologyGraph` as an isolated runtime data structure. It implements directed `connect_nodes(source, target)` and `disconnect_edge(edge_id)`, allocates monotonically increasing edge IDs, enforces exact port-type compatibility, rejects missing/unknown nodes, self-edges, duplicates and capacity overflow, and increments revision only for successful mutations. Incoming/outgoing capacities are uniform constants of 2. Coupling remains a fixed internal default and is not an argument to player operations.

The domain test runner now includes:
- invalid-operation atomicity and revision stability;
- stable/non-reused edge IDs;
- deep snapshot isolation;
- outgoing and incoming capacity checks;
- two distinct scripted topology goals evaluated by the existing vibration model;
- unrelated-target negative control;
- prerequisite-edge removal counterfactuals.

The capability fixture uses the same generic operations and propagation law. It is transparent test code, not player evidence. [Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814) completed successfully for code/test commit `251730e`; decoded job log confirms 160 passed / 0 failed. Subsequent documentation-only commits were not covered.

### Implementation limitations discovered
- The graph is not integrated into the main scene or input controls.
- The test fixture still chooses the topology programmatically; it does not show that a player can discover compatible ports or construct a useful network.
- The physical model still uses a strongest-path approximation and fixed coupling.
- The port type is a coarse abstraction, not yet communicated through in-world affordances.
- Capacity 2 is a uniform convenience constraint, not a physical law.



## Design correction — physical cable reciprocity audit (2026-12-20)

The initial directed-edge contract is not yet justified for an ordinary passive cable. The current vibration model traverses only `from` to `to`, while the proposed diegetic interaction presents one physical cable attachment without a one-way mechanism. A passive, linear, time-invariant mechanical connection is ordinarily reciprocal under the applicable assumptions; non-reciprocal behavior requires an explicit mechanism/material model.

See [reciprocity audit](reciprocity-audit.md). Before connecting cable-end interaction to this graph, revise the physical topology to one undirected edge with one stable ID and symmetric traversal. Do not create two unrelated directed edges to fake bidirectionality. Explicit directional components may be added later as a separate, physically grounded model.

This correction changes the earlier directed-edge decision; the earlier implementation and its 160-test result remain historically valid for the directed prototype, but they do not validate the revised physical-cable model. Required follow-up: reverse-source propagation, disconnect-in-both-directions, endpoint capacity accounting, and regression of both capability goals. No implementation or CI result is claimed for this correction.


## Implementation correction — undirected physical edges (2026-12-20)

The passive-cable design correction is implemented. TopologyGraph stores one physical edge as `{edge_id, a, b, coupling}`. Reversing endpoint order is a duplicate. Capacity is counted once at each endpoint. VibrationModel traverses these physical edges in either direction. Legacy `from/to` directed input remains supported for older signal-routing fixtures only; the physical TopologyGraph API no longer emits it.

Added regression checks for reverse-source propagation, reverse-order duplicate rejection, one-edge identity, endpoint capacity, and disconnecting propagation in both directions. Existing two-goal fixtures now use undirected physical edges.

Code commits: `00e689a`, `8bc3be1`, `7a2d21a`. GitHub Actions Run #56 (ID 50529514075) was triggered for the test commit and was still in progress when this note was written. No test count or success is claimed until its job log confirms the result.

Limitations: symmetric reachability is a topology-level approximation, not quantitative proof of mechanical transfer-function reciprocity. The strongest-path model remains simplified. No player-facing interaction or human playtest exists.


### CI correction follow-up
Run #56 failed with 137 passed / 7 failed because VibrationModel's two inferred booleans did not compile; the capacity assertion also incorrectly rejected a valid second incident edge. Both issues were corrected in commits `9fd703e` and `cb3dfd1`. Run #59 (ID 50529616194), targeting `cb3dfd1`, was queued at the time of this update. No result is claimed yet.
