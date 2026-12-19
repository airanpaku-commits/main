# Generic topology operation specification (design gate)

## Status
Design specification only. No runtime code or test was changed in this session. The operation is not implemented and no player study has been run.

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
