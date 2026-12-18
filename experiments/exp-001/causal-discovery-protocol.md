# Experiment 002 — Causal Discovery Under Intervention

**Status:** protocol drafted; implementation and agent evaluation not yet run  
**Date:** 2026-12-19

## Research question

Can a resolver infer a previously unlisted interaction from object properties and controlled observations, distinguish causal effects from correlation, and produce a state transition that expands the player's available actions?

## Hypotheses

- H1: A resolver given object descriptions and intervention outcomes can propose an interaction absent from the baseline examples.
- H2: Paired interventions reduce false causal claims compared with passive co-occurrence.
- H3: An accepted interaction creates a persistent downstream affordance that changes reachable player actions.

These are hypotheses, not results.

## Baselines

1. **Fixed baseline:** current MockInteractionResolver, with explicit water/metal, battery/metal, and rope/wood branches.
2. **Property-only baseline:** a deterministic candidate generator using declared properties and generic operation primitives, with no pair-specific recipes. Its primitives must be documented as prior knowledge.
3. **Candidate resolver:** optional later adapter. No paid API, external inference endpoint, or external cost. Do not connect an AI adapter until an approved zero-cost/local path is available.

## Controlled scenario design

Create matched worlds from the same initial snapshot. For each candidate relation:
- **Treatment:** perform the proposed intervention on the candidate cause.
- **Control:** repeat with only that cause absent or disabled.
- **Negative control:** vary an unrelated property while the proposed cause is absent.
- **Persistence check:** apply the accepted transition, take a fresh snapshot, and test the downstream action.
- **Replay check:** resubmit a proposal based on the old revision and verify rejection without duplicate resource consumption.

Co-occurrence is not sufficient evidence. A relation needs an intervention and a matched counterfactual.

## Split and leakage prevention

Keep the existing water/metal, battery/metal, and rope/wood examples in the known set. Freeze at least one object pair and one property combination as hold-outs before candidate evaluation. Do not expose expected hold-out outcomes to candidate rules or prompts.

## Acceptance criteria

| Dimension | Minimum evidence |
|---|---|
| Novelty | Candidate is absent from explicit baseline examples and is not a renamed equivalent |
| Causal support | Treatment succeeds; matched control and negative control do not produce the same result |
| Validity | Malformed, out-of-range, contradictory, or stale proposals are rejected |
| Persistence | Result survives snapshots and affects a later action |
| Generalization | A frozen hold-out succeeds without pair-specific code |
| Player value | A human discovers/uses the affordance and reports a meaningful change in choice or strategy |

Automated tests can establish validity and persistence, not whether the experience is fun. Player value remains unmeasured until actual play sessions.

## Data to record

For every case, store initial snapshot, intervention, control, resolver input, raw proposal, validation result, resulting snapshot, history/revision, downstream action availability, and why the case is or is not causal.

## Risks and limitations

- Generic operation primitives may encode hidden assumptions; document every primitive.
- A generated explanation can sound causal without identifying an intervention effect.
- Small hand-designed hold-outs cannot establish broad generalization.
- A technically novel transition may not be interesting.
- No AI model is connected; no model-performance claim is possible.

## Decision gate

Implement the paired-intervention harness first. Only after deterministic controls are reliable should a resolver be evaluated. Do not introduce a paid API or claim novel interaction generation from hand-authored proposals.
