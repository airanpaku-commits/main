# Reciprocity audit: physical cable vs directed signal edge

Date: 2026-12-20

## Status
Design correction required before connecting the diegetic cable interaction to the runtime graph. No runtime code changed in this session.

## Question
Does a physical cable attachment justify the current directed edge semantics in TopologyGraph and VibrationModel?

## Verified project facts
- `TopologyGraph.connect_nodes(source, target)` stores a directed edge with `from` and `to`.
- `VibrationModel.propagate()` builds adjacency only from `from` to `to`; it cannot propagate from the target back to the source through the same edge.
- The diegetic interaction proposal describes a cable end attached to an object contact. It does not currently describe a one-way mechanical coupler, diode, ratchet, or other non-reciprocal component.
- The current scene remains a Control-based panel; the generic graph is isolated from player input. No physical cable endpoint interaction exists yet.
- The two-goal fixture verifies forward reachability only. It does not test reverse excitation.

## Research checked
- Rayleigh reciprocity for stable, finite, passive, linear dynamical systems with reversible (bilateral) elements is summarized in the 2010 review “Reciprocity Measurements in Acoustical and Mechano-Acoustical Systems”: https://dael.euracoustics.org/bin/EAA/aaua_dl?document_id=64903
- The mechanical 2-port reciprocity discussion in “Acoustical reciprocity” explains source/observation point exchange for reciprocal systems: https://pure.tue.nl/ws/portalfiles/portal/47020548/627040-1.pdf
- Non-reciprocal transmission is possible, but requires a mechanism/material/architecture that breaks reciprocity; it must not be assumed merely because a graph API uses directed edges: https://www.nature.com/articles/s41598-020-77949-4

These sources support a conditional physical principle, not the claim that every real cable/system is reciprocal. The simplified prototype has not specified nonlinear, active, time-varying, unilateral, or non-reciprocal elements.

## Finding
The current directed edge is a causal signal-routing abstraction, not yet a defensible model of an ordinary passive cable connection. Mapping “attach cable end” directly to one directed edge would silently tell players that the connection transmits only one way. That mismatch would undermine prediction and causal explanation.

This is a design inconsistency, not a CI failure.

## Alternatives considered
1. Keep directed edges and explain every cable as a one-way transmission component — rejected for the current ordinary cable fiction; it would require an explicit physical mechanism and visible affordance.
2. Create reciprocal paired directed edges automatically — possible, but risks duplicating physical connection identity and complicating capacity/disconnect semantics.
3. Represent the physical attachment as one undirected connection and let the vibration model traverse it from either endpoint — selected for the first passive-cable experiment.
4. Add directional couplers as a later, explicitly modeled component type — deferred until there is a player-facing reason to discover directional transmission.

## Decision
Before implementing the cable-end controller, revise the topology contract so one physical connection has one stable edge ID and two endpoints, with symmetric traversal in the current passive-cable model. Preserve a separate future extension point for explicitly non-reciprocal components. Do not silently reinterpret the current directed graph in the UI layer.

## Required follow-up tests
- A—B connection permits propagation A→B and B→A under the same passive connection.
- Disconnecting the one physical edge disables propagation in both directions.
- The same edge ID is used regardless of which endpoint initiated attachment.
- Capacity counts physical connections once at each endpoint.
- Existing selective-routing goals remain expressible using undirected topology; negative controls still hold.
- If asymmetric behavior is later introduced, require an explicit component/model property and a test demonstrating the mechanism.

## Limitations and unresolved questions
- The current strongest-path model is not a full mechanical wave solver. Symmetric graph traversal is only a topology-level reciprocity approximation.
- Endpoint masses, stiffnesses and damping may yield different received amplitudes when source and receiver are exchanged; do not test raw amplitude equality without defining conjugate input/output quantities and a proper transfer-function model.
- The current edge coupling and capacity values remain provisional.
- Human understanding, transfer, novelty and enjoyment remain untested.

## Next step
Implement a minimal undirected physical-edge contract and symmetric traversal, update the capability fixture, and run deterministic reverse-source and disconnect tests before adding any cable-end UI.
