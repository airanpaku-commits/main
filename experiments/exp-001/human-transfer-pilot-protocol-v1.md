# Human Transfer Pilot Protocol v1

**Date:** 2026-12-24  
**Status:** protocol only; no participant recruitment, session, or result has occurred.

## 1. Research question

Can a player discover a causal relation by physically intervening in a visible topology, then use that relation without explanation in a structurally different topology?

This is narrower than generic hidden-rule discovery. The candidate experience is the combination of embodied intervention, qualitative observation, a player-formed causal model, and unaided transfer. This is a hypothesis, not a novelty claim.

## 2. Current evidence boundary

The current repository contains:
- a participant-facing spatial topology interaction and qualitative observation path;
- consent-gated participant recording of attempts, resolutions, and displayed observations;
- a phase-aware recorder and participant-only trace export API;
- automated tests, but no human pilot evidence.

The project deployment target is still undeclared in `project.godot`; the participant-facing Trace Vault destination UI is incomplete. A pilot must not begin until the actual executable build, consent flow, and safe trace handling have been exercised manually on the intended device.

## 3. Pilot scope

Run a formative feasibility pilot with **5–8 adult volunteers** only after the readiness gates below pass. This is a convenience sample for discovering usability and protocol defects, not a powered hypothesis test or population estimate. Do not report inferential significance or generalize prevalence from this sample.

No paid AI API, external inference service, public recruitment post, remote telemetry, or third-party data collection is required. The first pilot uses the deterministic local model and the same authored mechanism for every participant.

## 4. Session flow

1. **Briefing and consent:** explain the task, duration, recording choice, local storage, export and deletion separately. Recording defaults to off. A participant may play without recording or stop at any time.
2. **Unprompted discovery (Topology A):** show only the task objective and legal physical actions. Do not name the hidden causal relation, mechanism, target, or expected result. Allow free inspection and intervention. Record all displayed observations and committed attempts only if recording was separately accepted.
3. **Model commitment:** before any answer feedback, ask the participant to explain in their own words what they believe causes what, identify at least one alternative explanation, and predict outcomes for a small fixed set of untried interventions. Do not correct the answer.
4. **Transfer (Topology B):** present a non-isomorphic topology that preserves the relevant mechanism but changes layout, component identity/order, or path structure. Do not show the A solution or provide a tutorial. Ask for a prediction before the first B intervention, then allow a fixed action budget.
5. **Debrief:** ask what they discovered, what evidence changed their mind, what remained uncertain, and whether the discovery changed what they felt able to do. Separate spontaneous comments from prompted ratings.
6. **Data choice:** after the session, offer local save, export and deletion as independent decisions. Do not auto-save or upload.

The exact B phase ordering must be reconciled with `b-trial-coordinator-contract.md` before UI integration: that contract requires a committed forecast before B's first topology mutation. Do not silently combine the A discovery phase and B forecast phase.

## 5. Scenario controls

- A and B must share the same causal mechanism but must not be isomorphic copies with only cosmetic labels changed.
- Publish the public action vocabulary and observation categories before the pilot.
- Freeze the topology pair, initial states, action budget, and scoring rubric before the first participant. Record a version and content hash for integrity.
- Keep evaluator target labels and expected outcomes out of participant UI, recorder payloads, and exported traces.
- The repository is public. A hash here does **not** make an answer key secret. Keep any genuinely blind answer key outside the public repository and outside the participant process. If no independent private evaluator boundary is available, call the trial transparent/public rather than blind.
- Include at least one negative-control prediction whose outcome distinguishes the proposed cause from a plausible unrelated correlate.
- Replay every captured action sequence deterministically before scoring it.

## 6. Measures — report separately

### Primary feasibility measures
- **Unaided transfer:** whether the first committed B prediction is correct before B feedback, and whether the participant selects an intervention consistent with their stated model.
- **Causal explanation:** whether the participant identifies cause, mechanism, conditions, and a counterfactual that would change the outcome.
- **Evidence quality:** whether the participant performed a discriminating intervention rather than merely repeating a successful action.
- **Transfer distance:** a predeclared structural-difference checklist for A versus B; do not call a cosmetic relabeling transfer.

### Secondary measures
- time and number of interventions to first useful discovery;
- number of distinct hypotheses considered;
- revisions after contradictory evidence;
- successful use of the discovered affordance;
- perceived agency, clarity, frustration, surprise, and enjoyment (brief post-task ratings plus open comments).

Do not collapse these into one score. A correct prediction alone may be guessing; a successful action alone may be trial-and-error. Report both behavior and explanation.

## 7. Scoring rubric

Use a 0–2 rubric for each explanation dimension, with examples frozen before sessions:
- causal direction: absent / ambiguous / explicit;
- mechanism: absent / partial / coherent;
- boundary conditions: absent / one condition / multiple discriminating conditions;
- counterfactual: absent / vague / predicts a specific changed outcome;
- transfer rationale: absent / analogy only / maps the relation to changed B structure.

Two reviewers should score de-identified notes independently where feasible. Resolve disagreements by recording both initial scores and the adjudication rationale; do not overwrite raw judgments. If only one reviewer is available, mark scoring as single-rater exploratory.

## 8. Readiness gates

Do not recruit until all are true:
1. Intended platform and exact build are declared.
2. Manual smoke test confirms controls, touch/mouse behavior as applicable, readable observations, and no evaluator leakage.
3. Recording consent refusal leaves no trace; acceptance records only participant-visible events.
4. Session finish closes capture; local save, export and delete each require their own explicit consent.
5. Exported JSON is inspected and contains no evaluator-only fields, answer key, personal identifiers, or filesystem paths.
6. A full A-to-B scripted rehearsal replays deterministically and verifies the scoring key separately.
7. A participant information/consent text and data-retention/deletion procedure exist.

## 9. Stop and revise criteria

Pause the pilot and fix the build/protocol if any participant:
- cannot identify the available physical action without facilitator coaching;
- mistakes an evaluator-only label or receives answer-revealing feedback;
- loses a trace, receives an incorrect observation, or encounters a state that cannot be replayed;
- cannot decline recording or request deletion as described.

If most participants only brute-force the action budget without forming a causal explanation, do not label this discovery. Revise observability, action affordances, or the scenario and run a new versioned pilot.

## 10. Interpretation limits

A 5–8 person formative pilot can reveal comprehension failures, interaction friction, obvious transfer failures, and promising qualitative experiences. It cannot establish statistical effectiveness, novelty across the game industry, long-term retention, or superiority over existing games. DiG-bench already establishes a substantial adjacent field of interactive rule discovery; the pilot tests the narrower embodied human transfer hypothesis, not whether hidden-rule games are new.

## 11. Verified external precedent

- Battleday et al., **DiG-bench: Discovery in Games**, arXiv:2608.12593, posted 2026-08-12. The paper describes 70 text-based discovery games, with 21 public and the remainder private; all were solved by at least one human on a first attempt. Its human plays were used to establish beatability, not to make generalizable claims about human discovery behavior. Sources: https://arxiv.org/abs/2608.12593 and https://digbench.ai/.
- The benchmark uses matched information/action budgets for humans and agents and separates game completion from step efficiency. This supports predeclaring comparable information and action budgets, but its text interface differs from this prototype's embodied topology interaction.

## 12. Next step

Complete the platform declaration and manual readiness rehearsal. Then run one internal scripted rehearsal with no participant data, inspect the full trace and export, and only after all gates pass recruit the small formative sample. No participant sessions have been run as of this version.
