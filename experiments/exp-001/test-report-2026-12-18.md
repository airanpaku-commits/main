# Experiment 001 — Test Report

## Executed run

- Runtime: Godot 4.4.1 stable
- Mode: headless
- Workflow: GitHub Actions — Godot headless tests
- Run: https://github.com/airanpaku-commits/main/actions/runs/50314305949
- Tested commit: c6a642f5cbe3d566e40372d6d6761209d9617731
- Result: **Success**
- Domain tests: **19 passed, 0 failed**
- Project import / script scan: passed

## Coverage

- Water-to-metal interaction changes the metal plate state.
- A subsequent battery-to-wet-metal interaction changes battery charge.
- Rope-to-wood attachment persists.
- Snapshots are deep copies.
- Invalid proposals are rejected atomically.
- Invalid values, types, immutable properties, and duplicate property changes are rejected.
- Unrecognized actions do not mutate world state and can be recorded as no-ops.

## Verification boundary

This run verifies the state model and deterministic mock resolver, not AI-generated interactions. The AI API is not connected.

A main-scene startup smoke test has since been added to the test runner and CI workflow. It is not included in the run above, so it must not be treated as passed until a subsequent workflow run executes it.
