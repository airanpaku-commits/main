# Micro-scenario 001 — The Listening Span

**Date:** 2026-12-19  
**Status:** design hypothesis only; not implemented or playtested  
**Purpose:** test whether a player can discover a reusable world property through low-cost experimentation, then exploit it to create a route that is not presented as a recipe.

## Player-facing premise

The player is in a small flooded service chamber. A raised exit is separated by a gap. The room contains a loose metal strip, two hanging masses, a taut cable, a wooden panel, and a sealed gate. The interface initially exposes only ordinary actions: inspect, move, strike, attach, and wait. It does not name resonance, frequency, or the gate's mechanism.

The intended experience is not "guess the developer's combination". It is noticing that the same object behaves differently depending on how it is constrained and what is touching it, forming a hypothesis, testing it, and using the discovered effect to reach the exit.

## Design hypothesis

A player may infer a transferable property (vibration transmission / resonance) from at least two distinct observations, and use it in a third situation. If players only try random combinations or need a hidden recipe hint, the scenario fails.

## Candidate underlying mechanism (transparent to evaluator)

A simple deterministic simulation assigns each object:
- mass
- stiffness
- damping
- connection state
- vibration amplitude and frequency

A strike injects an impulse. Connected objects transmit attenuated vibration. A gate sensor responds when its input amplitude exceeds a threshold within a frequency band. The player is not shown these values directly; observations expose qualitative cues (rattle, hum, movement, decay).

This is a deliberately small, disclosed mechanism. It is not evidence of emergent physics or novel AI reasoning. The point is to test discoverability and transfer.

## Player loop

1. Inspect objects and receive qualitative descriptions, not numeric hidden parameters.
2. Perform one action at a time; after each action, observe sound and movement.
3. Compare a free-hanging strip with the same strip attached to the cable.
4. Form a hypothesis about how vibration travels through connected objects.
5. Test the hypothesis on the wooden panel / hanging mass arrangement.
6. If a valid path is found, transmit a suitable vibration to the gate sensor.
7. Use the opened gate to cross the gap; record whether the player understood the mechanism or merely stumbled into success.

## Falsifiable evaluation

Record, without collapsing into one score:
- discovery: did the player state a causal hypothesis before the final attempt?
- evidence: did the hypothesis predict an untried intervention?
- transfer: did the player use the inferred property in a different object arrangement?
- exploitation: did it create a new route or meaningful option?
- efficiency: number of actions and resets before discovery
- experience: perceived agency, surprise, frustration, and whether feedback made experimentation legible

A successful run requires (a) a pre-outcome hypothesis, (b) a correct prediction on a withheld-in-session test arrangement, and (c) successful exploitation. Goal completion alone is insufficient.

## Controls and negative outcomes

- Random-search control: compare action count and success without asking the player to verbalize a mechanism.
- Misleading-cue variant: include one visually connected but mechanically damped object; verify that cues do not imply a false universal rule.
- No-transfer result: if players learn only a single exact sequence, classify as recipe learning, not mechanism discovery.
- Noisy-feedback result: if players cannot distinguish signal from noise, redesign observation feedback before adding complexity.

## Scope guardrails

- No AI API or paid service.
- No pair-specific resolver branch is allowed in the eventual property-only baseline.
- All simulation parameters and generic operations must be disclosed in the public benchmark record; this case is transparent, not blind.
- Do not claim player-discovery success until actual human playtests are run.
- Do not claim this experience is unprecedented. The experiment asks whether this particular combination of hidden mechanism, legible feedback, transfer, and player-authored hypothesis is compelling.

## Alternatives considered

- A pure free-form text interaction toy was rejected for this first player test: it risks measuring language-model plausibility rather than player experimentation.
- A large systemic sandbox was deferred: too many interacting variables would make failed discovery hard to diagnose.
- A conventional switch puzzle was rejected: it would test sequence recall rather than transferable mechanism discovery.

## Next implementation step

Build a minimal playable room with only the five actions above and deterministic vibration propagation. Add replayable action/observation logs before balancing. Run internal scripted traces first, then recruit human testers only when the scenario can be reset and replayed reliably.

## Session result

This document defines a testable experience hypothesis. No Godot scene, physics simulation, player study, or CI test was created or run in this session.
