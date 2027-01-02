# E topology abstraction v1 — 2027-01-02

Source freeze: 964e4f9d30b065486b722cb9b0e15391c5af4edf, prototypes/exp-001-godot/scripts/{spatial_room,port_topology_graph,cable_interaction_controller}.gd.
Question: what undirected external matchings are reachable using the actual room's drag/reattach affordance?
Hypothesis: topology is finite and cannot create a third external attachment.
This is an independent executable abstraction, NOT Godot execution or the frozen full comparative suite. No participant data. Public, not blind.
Ports 0 metal, 1 cable A, 2 cable B, 3 receiver, 4 panel. Capacity one; same-component edges forbidden. Initial edges 01 and 23. Internal cable link is fixed and omitted from matching identity. All external couplings remain 0.8. Drag keeps held endpoint and replaces its partner; dropping onto current partner is accepted no-op. Empty endpoint cannot attach because only one port is free. No detach action in room UI. Cancel and strike leave topology unchanged. Revision, attachment IDs, physical propagation, timing and observation histories are not modeled. No claim about full state space.
Reproduce with Python 3, no dependencies:
```python
from collections import deque
components = (0,1,1,2,3)
def canonical(edges):
    return tuple(sorted(tuple(sorted(e)) for e in edges))
initial = canonical([(0,1),(2,3)])
queue = deque([initial])
distance = {initial:0}
accepted = rejected = 0
while queue:
    state = queue.popleft()
    for a in range(5):
        for b in range(5):
            edge = next((e for e in state if a in e), None)
            other = next((p for p in edge if p != a), None) if edge else None
            if components[a] == components[b] or edge is None or (b != other and any(b in e for e in state)):
                rejected += 1
                continue
            accepted += 1
            new = canonical([e for e in state if e != edge] + [(a,b)])
            if new not in distance:
                distance[new] = distance[state]+1
                queue.append(new)
print(sorted(distance.items()))
print(len(distance), accepted, rejected, max(distance.values()))
assert (len(distance), accepted, rejected, max(distance.values())) == (12,90,210,3)
```
Observed in equivalent JavaScript BFS in the research session: 12 matchings, 90 accepted and 210 rejected ordered endpoint pairs (including same endpoint attempts), maximum shortest distance 3. States by depth: 0: 01,23; 1: 04,23 / 14,23 / 01,24 / 01,34; 2: 04,13 / 02,14 / 03,14 / 03,24 / 13,24 / 02,34; 3: 02,13. Python transcription not executed in this session.
Alternative: directly exercise Godot room/controller for each witness; preferred next step to detect abstraction mismatch. No F/R/R0 score; no held-out feasibility established. Next freeze observation predicates and matched F cases before tuning R; verify actual propagation and rejection atomicity using Godot. No novelty or AI necessity claim.
CI before this docs-only addition: #528 tested 5c7532363548452f9f01c63bbe0281ce1716be62, historical 871/0 per Godot version; no new runtime test. Issues and PRs empty; Discussions disabled at pre-write audit.
