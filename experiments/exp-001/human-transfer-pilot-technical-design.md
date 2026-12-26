# Human transfer pilot — technical design supplement

**Date:** 2026-12-24  
**Status:** design only; no participant-facing pilot build or human result.

## System boundary

- **Room:** owns visible topology, input, authoritative graph changes, and exact qualitative observations shown.
- **Session coordinator:** owns recording consent, phase transitions, forecast commitment, finish gate, and event ordering. It receives participant-safe room events only.
- **Trace store:** local persistence/export/delete with independent explicit consent for each operation.
- **Evaluator:** separate from participant room, coordinator, recorder and export. It owns target labels and expected outcomes. Same-process separation is not a security sandbox.
- **Pilot operator:** reads the predeclared protocol and does not coach the participant toward the answer.

## Required event chronology

1. recording consent decision (not recorded as a participant event if declined);
2. session start with build ID, participant-safe initial revision and non-identifying topology fingerprint;
3. A-phase action attempts and resolutions, with attempt sequence and pickup timestamp;
4. observations emitted from the exact same presentation DTO passed to the UI;
5. explicit phase transition;
6. forecast commitment before the first B intervention;
7. B-phase attempts, resolutions and observations;
8. forecast outcome reveal only after commitment and at the protocol-defined point;
9. finish closes the capture gate;
10. separate local-save, export and delete consent decisions.

Never store raw evaluator fixture dictionaries, target/decoy roles, answer-key values, raw physics parameters, personal identifiers, or filesystem paths in participant traces.

## Replay and scoring

- Trace schema and scenario version are required.
- Replay must reproduce participant-visible observations and graph revisions from the same initial public state.
- Scoring reads a separate evaluator artifact; it must not mutate or enrich the participant trace.
- Record raw event sequence and raw independent reviewer scores. Derived scores are versioned outputs, not replacements.
- If the answer key is in the public repository, the evaluation is public/transparent, not blind. A public hash only proves integrity.

## Failure handling

- A declined recording choice must leave the game playable with no recorder.
- A failed local write must preserve the previous valid trace and surface failure; never display success optimistically.
- Export cancellation must leave the stored trace unchanged.
- Deletion must verify final, temporary and backup artifacts are absent before reporting success.
- A partial or malformed trace must be excluded from scoring but retained only if the participant has consented and retention policy allows it.

## Implementation gate

The project currently has no declared deployment target in `project.godot`. Do not implement a universal destination picker. Once a platform is selected, implement one adapter and test cancel, overwrite, write failure, success, reload and deletion on that actual target.

## Sources

- DiG-bench paper: https://arxiv.org/abs/2608.12593 (2026-08-12).
- DiG-bench benchmark and protocol: https://digbench.ai/.
- Existing repository contracts: `b-trial-coordinator-contract.md`, `discovery-benchmark-v1.md`, `causal-discovery-protocol.md`, and `trace-vault-ui-contract.md`.


## Session 183 — deployment-target gate (2026-12-27)

The current main tree has no `export_presets.cfg`, and `project.godot` does not declare a deployment target. The headless CI workflow tests import, main-scene startup and domain tests only; it does not install export templates or execute an export.

**Decision:** do not add a speculative Windows, Web or mobile preset and do not create a universal destination picker. Select one pilot target from the participant-access and trace-storage requirements first. Then implement one target-specific adapter and test export launch, cancel, overwrite, write failure, save, reload and deletion on that actual target.

The exact current main SHA `460023fddf0131598f04277b19984999efae03f7` is covered by Run #514 (ID `51968127822`): Godot 4.8.0 job `160676565843` and Godot 4.4.1 job `160676566177` each completed all 8 steps and report 871 passed / 0 failed. This is headless evidence only, not export or platform evidence. https://github.com/airanpaku-commits/main/actions/runs/51968127822.

The earlier audit's description of `49d66cd` as a sibling of current main was incorrect: raw commit parents and GitHub compare show it is an ancestor of `460023f`. No branch repair is required.

Current public engine facts (checked 2026-12-27): Godot 4.8-stable was released 2026-12-10; 4.9-dev1 dated 2026-12-23 is development-only. Official archive: https://godotengine.org/download/archive/. Support policy: https://docs.godotengine.org/en/stable/about/release_policy.html.

No participant build or human result exists. Forecast agreement, first accepted intervention, adaptation, belief revision, comprehension and enjoyment remain separate planned measures; no novelty or transfer claim is supported.
