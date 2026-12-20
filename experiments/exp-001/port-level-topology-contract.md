# Port-level topology contract (design proposal, 2026-12-20)

## Status and question

Design gate only. No runtime port implementation or spatial interaction exists yet.

Can the graph represent the physical ends of a component independently, while preserving a component's internal transmission path, without moving compatibility or capacity rules into the UI controller?

## Hypothesis

Represent a component as an object with stable, component-owned ports. Player-created attachments join two specific ports. Internal transmission between ports belongs to the component definition and is not a player-created attachment. This lets the player rewire external topology without deleting the cable's internal continuity.

This is a structural capability hypothesis, not evidence of player discovery or a novel experience.

## Proposed model

### Component

- `component_id`: stable unique identity.
- `ports`: map of stable `port_id` to a port declaration.
- `internal_links`: component-owned transfer relations between its own ports; not editable by the generic attach/detach action.

### Port declaration

- `port_id`: unique within its owning component.
- `compatibility_class`: declared physical interface class; not inferred from display name.
- `capacity`: maximum number of external attachments for this port.
- Optional physical parameters must be explicit and validated; no hidden controller defaults.

Compatibility is symmetric: two ports are compatible only when their declared compatibility relation says so in both directions. The first implementation may use exact compatibility-class equality, but that is a deliberately narrow baseline, not a universal physical law. Do not silently treat empty/missing classes as compatible.

### External attachment

- `connection_id`: graph-owned stable identity, never reused during a graph lifetime.
- `a` and `b`: endpoint references, each containing `component_id` and `port_id`.
- `coupling`: retained as an explicit validated attachment property for the existing vibration approximation.

An attachment joins ports, not whole components. Duplicate detection is unordered: A:p1—B:p2 and B:p2—A:p1 are the same physical attachment. Connecting A:p1 to B:p2 must not consume capacity on A:p2 or B:p1.

### Internal transfer

A cable with ports `end_a` and `end_b` has an internal link between those ports. The link is owned by the cable component and remains present when either external end is detached. The propagation adapter expands a component graph into a port-level propagation graph using:
1. external attachment edges between port vertices;
2. component-internal transfer links between ports of the same component.

The current vibration model consumes node-level edges. Do not silently overload its schema. Add an explicit, deterministic projection/adapter and test that a signal traverses source contact → cable end A → cable internal link → cable end B → target contact, and also traverses the reverse direction for passive links.

## Invariants

1. Port IDs are unique within a component; component IDs are unique in the graph.
2. Every attachment references two existing ports on distinct components.
3. Compatibility is checked by the graph, symmetrically, before mutation.
4. Capacity is counted per port, not per component.
5. Duplicate endpoint pairs are rejected independent of endpoint order.
6. A rejected operation leaves graph state, revision, and next connection identity unchanged.
7. A successful attach/detach changes revision exactly once.
8. Detach identifies one exact `connection_id`; it cannot remove another attachment sharing a component.
9. Internal links are validated at component registration and cannot be removed by external detach.
10. Snapshots deep-copy components, ports, internal links, attachments and revision.
11. Display names and goal labels never participate in identity, compatibility, capacity or propagation.
12. Existing authored Listening Span coupling 0.8 remains unchanged through migration and reset.

## Deterministic acceptance tests

- Create a cable with two distinct ports and one internal passive link.
- Attach metal to cable end A and weight to cable end B; assert two different port references.
- Attempt to attach a second target to occupied end B; reject without changing snapshot/revision.
- Attach a second target to a separate available port; it must succeed when capacity permits.
- Reverse endpoint order for an existing pair; reject as duplicate.
- Use incompatible classes; reject atomically.
- Exhaust one port's capacity while another port on the same component remains available.
- Detach by connection ID; only that attachment disappears; the internal cable link remains.
- Verify propagation from metal through cable to weight and in reverse.
- Verify detaching either external attachment blocks only paths that depend on it.
- Verify coupling 0.8 survives attach, detach/re-attach and baseline reset.
- Verify deep snapshot isolation and deterministic replay of the same operation sequence.
- Run two distinct goal structures using only generic attach/detach; include a prerequisite-removal counterfactual.

## Alternatives considered

1. Keep whole-node edges and store occupied cable ends in the controller. Rejected: graph invariants would be split across layers and hidden object-specific assumptions would accumulate.
2. Model each cable end as a separate graph node and add a special fixed cable edge. Viable as an implementation shortcut, but it obscures ownership and makes reusable multi-port components awkward.
3. Add explicit ports to components and separate internal transfer from external attachments. Selected: slightly more schema work, but it matches the physical distinction and keeps controller logic thin.
4. Use arbitrary compatibility predicates or AI-generated port rules immediately. Deferred: too much expressivity before basic identity/capacity semantics are proven; it also makes deterministic validation harder.

## Migration plan

1. Add port declarations and internal links while retaining the old node-level API temporarily.
2. Add port-level attach/detach and snapshots without changing the existing scene.
3. Add an explicit port-to-vibration projection and preserve coupling 0.8.
4. Migrate the existing metal–cable and cable–weight topology; keep legacy tests until parity is established.
5. Add a spatial controller that only maps pointer/touch events to port IDs and connection IDs.
6. Remove the legacy API only after all call sites and tests migrate.

## Sources and verified repository facts

- Repository source inspected: `prototypes/exp-001-godot/scripts/topology_graph.gd`, `main.gd`, `tests/test_runner.gd`, Experiment 001 README, technical design and diegetic interaction proposal.
- Current `TopologyGraph` stores one `port_type` per whole node and edges between node IDs; capacity is two per node. It cannot identify which end of a cable is occupied.
- Current `main.gd` creates a single cable node and uses an authored button to toggle the cable–weight edge. There is no spatial endpoint interaction.
- Current `VibrationModel` consumes node-level undirected edges; a port-level representation therefore needs a tested projection rather than an implicit schema change.

## Limitations and next step

This design does not establish a complete physical model. Exact compatibility classes, capacities and coupling are authored abstractions. The next step is a small implementation spike for port identity plus tests, not drag UI. After engine-level tests pass, implement the thin spatial controller. Human testing must still establish whether players infer the relation, transfer it to a held-out arrangement, and create a meaningful self-authored goal.


## Port-to-vibration adapter implementation — 2026-12-20

The isolated topology projection is now consumed by an explicit PortVibrationAdapter. The adapter accepts (1) a topology-only projection and (2) a separate map of physical node records keyed by the collision-safe component/port vertex ID. It emits the node/edge dictionaries required by VibrationModel without inventing mass, stiffness, or damping. It validates exact node coverage, positive mass/stiffness, non-negative damping, endpoint existence, unique edge IDs and coupling bounds.

The deterministic integration fixture uses metal/contact → cable/end_a → cable internal link → cable/end_b → weight/contact. It checks all four node records, three reciprocal links, preserved 0.8 coupling, forward and reverse propagation, and independent source-attachment and receiver-attachment removal counterfactuals. A missing physical record must be rejected rather than defaulted.

This is an adapter spike, not scene migration. Physical node parameters are still fixture-supplied; no material-derived parameter model exists. The test commit is 464cd6b; its Actions result must be checked before calling this validated.

## CI verification — 2026-12-20

- [GitHub Actions Run #89](https://github.com/airanpaku-commits/main/actions/runs/50570102154), for test commit 464cd6b9c5f9fba7f8bc2738973b61df67162983, completed successfully.
- Job test and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all completed successfully.
- Decoded job log confirms Godot 4.4.1 and **210 passed / 0 failed**. This includes the adapter integration/counterfactual tests.
- Run #90 for a later prototype README documentation commit was queued at the time of inspection; it is not needed to validate the adapter code and must not be described as complete.
