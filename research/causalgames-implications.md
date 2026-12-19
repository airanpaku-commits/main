# CausalGame and the limits of agent-side causal discovery

**Date:** 2026-12-19  
**Status:** literature note; source abstract reviewed, no reproduction

## Source and verified facts

- [CausalGame: Benchmarking Causal Thinking of LLM Agents in Games](https://proceedings.mlr.press/v306/chen26l.html), ICML 2026, PMLR 306:13726-13765.
- The paper describes 14 interactive game settings incorporating hidden confounders, selection bias and noisy measurements.
- Agents are asked to design experiments, collect observations and explain a final solution.
- The published abstract reports that 29 frontier LLM agents consistently failed to reliably recover the required causal relationships.

This is a claim reported by the paper's authors, not a result independently reproduced in this project. The full experimental details and artifacts have not been re-evaluated here.

## Implications for Beyond Fixed Rules

1. Do not assume that adding an LLM resolver gives the game a reliable causal-discovery capability. Strong models can still confuse correlation and causation under controlled interactive conditions.
2. Separate three questions:
   - Can the system propose a plausible mechanism?
   - Does intervention/negative-control evidence support that mechanism?
   - Can a human player understand and reuse it to create a new affordance?
3. The existing matched-trial and blind-context infrastructure addresses only part of the second question. It does not establish that a model can discover a cause, nor that a player gains new agency.
4. The next prototype should expose observations and interventions in a way that supports falsification, not merely provide a natural-language explanation after an outcome.

## Alternatives considered

- Connect an LLM resolver immediately: deferred because it would mix model errors with the unresolved player-experience question.
- Benchmark only model answer accuracy: rejected as insufficient; causal claims require interventions and negative controls.
- Build a deterministic, inspectable model first: selected as the next engineering step so the experiment can isolate player reasoning and affordance creation before introducing model variance.

## Decision

Keep the next experiment model-independent. Implement a deterministic vibration model, replayable action/observation traces, and two task framings over the same world model. Add positive, negative, misleading-cue and transfer cases. Only after those are testable should a local or otherwise cost-free resolver be compared against the deterministic baseline.

## Limitations and unresolved questions

- The abstract does not establish whether any specific benchmark task maps directly to this project's player-facing goal.
- No paper reproduction, model evaluation, human playtest, or new prototype code was performed in this research session.
- A deterministic model remains authored; it is a controlled instrument, not evidence of emergent physics or novelty.

## Next step

Implement the smallest deterministic vibration model and trace format. Before claiming discovery, require a correct prediction on an untried intervention and a counterexample that would falsify the proposed mechanism.
