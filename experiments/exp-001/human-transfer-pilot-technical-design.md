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


## Session 184 — deployment platform evidence (2026-12-27)

### Browser vs native desktop
The target remains unselected because participant device access, recruitment channel, installation tolerance and trace-retention expectations are not specified. The following verified Godot 4.8 platform facts affect that decision:

- Web `user://` is a virtual filesystem backed by IndexedDB: https://docs.godotengine.org/en/4.8/tutorials/io/data_paths.html.
- Web persistence depends on browser storage settings. Private browsing may prevent persistence; an embedded iframe may require third-party cookies. `OS.is_userfs_persistent()` is useful as a check but can return false positives: https://docs.godotengine.org/ja/4.x/tutorials/export/exporting_for_web.html.
- Browser tabs may pause processing when inactive: https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html.
- Native desktop `user://` uses the OS application-data directory and is writable in exported projects: https://docs.godotengine.org/en/4.8/tutorials/io/data_paths.html.

| Candidate | Advantage | Material risk | Gate |
|---|---|---|---|
| Web | URL access; low installation friction | IndexedDB persistence is conditional; explicit trace download/export and persistence checks needed | Choose only if browser access dominates and storage caveats are acceptable |
| Native desktop | Conventional writable OS user-data directory | Installation friction and OS-specific packaging/export validation | Choose if local trace reliability and controlled sessions dominate |
| Mobile native | Direct device access | App-private storage, lifecycle and platform-specific export/delete testing | Defer until a mobile cohort is defined |

**Decision:** no target selected. Selecting Web solely for convenience would assume participant access and browser-storage tolerance that the protocol does not establish. Selecting desktop would likewise assume participants can install an application. Keep the target-selection gate until those requirements are stated.

No export preset, runtime adapter or platform workflow was added in this session. The current headless CI remains unchanged. Once a target is selected, implement only that target and test export launch, cancellation, overwrite, write failure, save, reload and deletion.

### Evidence status
- Research is design-only; no participant-facing export or human result exists.
- No Web IndexedDB persistence behavior has been tested in this project.
- No native desktop export has been built or launched.
- Run #516 remains the last verified CI result: 871 passed / 0 failed on both Godot 4.4.1 and 4.8.0, for Prototype README SHA `6f969b3a163c5a8540989d5d4fdb18f8394329df`. It does not test export or this documentation update.


### Session 184 CI result
Run #517 (ID `51990458461`) verifies Prototype README commit `51a5e31b1ef8b4140e57824ea129cc2f37c6fb84`: Godot 4.4.1 job `160747239830` (101,683-character decoded log) and Godot 4.8.0 job `160747240199` (101,123-character decoded log) each completed all 8 workflow steps and reported 871 passed / 0 failed. Two malformed-JSON negative-fixture parser errors and the checkout Node.js 20 deprecation warning are expected/non-fatal. https://github.com/airanpaku-commits/main/actions/runs/51990458461. This is headless validation only; no export or browser persistence was tested.


### CI verification — Run #518
Run #518 (ID `51990564394`) verifies exact Prototype README commit `e8d1b3ab58bdb9162d1f3375cc457b66121e9d16`; exact commit-scoped push lookup now returns this run.
- Godot 4.8.0 job `160747578645`: all 8 steps succeeded; decoded log 101,048 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160747578951`: all 8 steps succeeded; decoded log 101,753 characters; **871 passed / 0 failed**.
- No actual GDScript script-error/failed-script-load diagnostic. Each log contains two expected malformed-JSON negative-fixture parser errors and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51990564394.
- This is headless project import/smoke/domain validation only; it does not test export, browser persistence, native file permissions or participant usability.


### CI verification — Run #519
Run #519 (ID `51990673786`) verifies exact Prototype README commit `9881e9f2241f9671514ebf8c055a54e2bb915d7a`; exact commit-scoped push lookup confirms the run.
- Godot 4.8.0 job `160747930540`: all 8 steps succeeded; decoded log 100,972 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160747930858`: all 8 steps succeeded; decoded log 101,762 characters; **871 passed / 0 failed**.
- No actual GDScript script-error/failed-script-load diagnostic. Each log contains two expected malformed-JSON negative-fixture parser errors and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51990673786.
- This is headless project import/smoke/domain validation only; it does not test export, browser persistence, native file permissions or participant usability.


### CI verification — Run #520
Run #520 (ID `51990761566`) verifies exact Prototype README commit `3cd48736f9fa15715c19e674d283f59e750da0d4`; exact commit-scoped push lookup confirms the run.
- Godot 4.8.0 job `160748203764`: all 8 steps succeeded; decoded log 100,970 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160748204023`: all 8 steps succeeded; decoded log 101,684 characters; **871 passed / 0 failed**.
- No actual GDScript script-error/failed-script-load diagnostic. Each log contains two expected malformed-JSON negative-fixture parser errors and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51990761566.
- This is headless project import/smoke/domain validation only; it does not test export, browser persistence, native file permissions or participant usability.


### CI verification — Run #521
Run #521 (ID `51990844767`) verifies exact Prototype README commit `cc2580340cb285ddd2ff9d4a0a3816427ed3ab68`; exact commit-scoped lookup should be checked again after workflow completion.
- Godot 4.4.1 job `160748465278`: all 8 steps succeeded; decoded log 101,762 characters; **871 passed / 0 failed**.
- Godot 4.8.0 job `160748465533`: all 8 steps succeeded; decoded log 100,978 characters; **871 passed / 0 failed**.
- No actual GDScript script-error/failed-script-load diagnostic. Each log contains two expected malformed-JSON negative-fixture parser errors and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51990844767.
- This is headless project import/smoke/domain validation only; it does not test export, browser persistence, native file permissions or participant usability.


## Session 185 — staged trace replacement evidence (2026-12-27)

Run #522 (ID `51990959153`) verifies exact main SHA `8dab1a2bf8babf29fa163f124feb25bbfd91570c`. Both Godot 4.4.1 job `160748832500` and Godot 4.8.0 job `160748832184` completed all 8 steps and report **871 passed / 0 failed**. Decoded logs are 101,682 and 101,051 characters respectively.

The logs explicitly show passing assertions that a failed staged trace replacement is reported, the previous valid trace remains preserved, and temporary files are cleaned after successful recovery. This strengthens the local trace-store failure-path evidence. It does **not** prove crash/power-loss atomicity, durable writes under OS failure, Web IndexedDB quota/persistence behavior, private-mode behavior, native export permissions or platform parity.

No runtime, schema, test or workflow changes were made in this session. The deployment-target gate remains: do not create an arbitrary preset until participant access and trace-retention requirements justify one. After selecting a target, test actual export/launch, cancel, overwrite, write failure, save, reload and deletion on that target.

Run URL: https://github.com/airanpaku-commits/main/actions/runs/51990959153.


### Session 185 — Run #523 trace-store contract detail

Run #523 (ID `51996718268`) verifies exact Prototype README commit `393ffbd06476dabc18a38b50a77f4ec27bc5451f`. Both Godot 4.8.0 job `160767183071` and Godot 4.4.1 job `160767183440` completed all 8 steps and report **871 passed / 0 failed**; decoded logs are 101,051 and 101,681 characters respectively. Exact commit-scoped push lookup confirms this run.

Both logs explicitly pass: staged replacement failure is reported; the previous valid trace is preserved; temporary files are cleaned after recovery; write failure is reported; and write failure leaves the previous valid trace unchanged. Source inspection of test_runner.gd confirms the fault cases use MemoryTraceFileSystem. The same in-memory test covers separate consent for save/export/delete, evaluator-only fixture exclusion from export, deletion of final/tmp/backup files with absence verification, idempotent deletion, and surfaced delete failure.

These tests establish deterministic behavior against the in-memory filesystem test double only. They do not establish OS filesystem atomicity, crash/power-loss durability, Web IndexedDB quota/persistence behavior, browser private-mode behavior, native export permissions, or platform parity. Do not describe these as real-device persistence tests.

No runtime, schema, test or workflow changes were made in Session 185. Deployment target remains gated on participant access and trace-retention requirements.

Run URL: https://github.com/airanpaku-commits/main/actions/runs/51996718268.

## Session 189 — Web export hosting and lifecycle constraints (2026-12-27)

### Research question
Does Godot 4.8's Web export impose cross-origin isolation requirements on a simple browser pilot, and does the default export mode materially change the Web-versus-desktop comparison?

### Hypothesis
A single-threaded Web export can reduce hosting friction because it avoids the SharedArrayBuffer/cross-origin-isolation headers required by threaded exports. This makes Web a more plausible low-installation-friction candidate, but does not resolve browser persistence, tab lifecycle, performance, or participant-access requirements.

### Verified facts and sources
- Godot 4.8 documents single-threaded Web export as the preferred and default mode since Godot 4.3. It avoids the cross-origin-isolation requirement of threaded Web export, at the cost of no engine threading and lower performance: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html.
- Enabling Web thread support requires cross-origin isolation and COOP/COEP response headers; GDExtension support also requires cross-origin isolation: same source.
- Web user:// persistence still depends on IndexedDB/browser storage. Private browsing may prevent persistence; embedded iframe use may require third-party cookies; OS.is_userfs_persistent() can produce false positives. Browser tabs pause processing while inactive: same source.
- PWA offline caching is not durable storage: browsers may evict cached assets under storage pressure or after inactivity. It must not be treated as a substitute for trace persistence or participant export: same source, PWA section.
- Default Web audio uses the browser Sample path; audio effects and some advanced audio features are unavailable in that mode. If the pilot later depends on these features, test the chosen playback mode explicitly: same source, Audio playback section.
- Before this documentation update, exact main SHA was be3b09adc37c15d15a48ebb9c216c3dd600f658c. Run #524 (ID 51996844252) has two successful headless jobs: Godot 4.4.1 job 160767577052 and Godot 4.8.0 job 160767577296; both completed all 8 steps and report 871 passed / 0 failed. Decoded logs are 101,682 and 101,047 characters. https://github.com/airanpaku-commits/main/actions/runs/51996844252.

### Alternatives and rationale
- Single-threaded Web: preferred starting point if browser access is later selected; simpler hosting and no COOP/COEP requirement, with performance/audio trade-offs to test.
- Threaded Web: only justify if measured workload needs threads or extensions; it adds cross-origin isolation and hosting constraints.
- Native desktop: still offers conventional OS application-data storage but requires installation and OS-specific packaging. It does not become preferable merely because Web storage is conditional.

### Decision
No deployment target is selected. The new fact reduces one Web hosting obstacle but does not provide evidence about participant devices, recruitment, installation tolerance, trace retention, or real IndexedDB behavior. Keep the existing target-selection gate. If Web is selected, begin with single-threaded export and explicitly test performance, audio needs, trace download/export, IndexedDB persistence, private mode, iframe embedding, inactive-tab behavior, and deletion. Do not enable PWA caching as a proxy for durable trace storage.

### Exact changes and test evidence
- Documentation-only addition to this technical design.
- No runtime, schema, tests, export preset, or CI workflow changes.
- Existing Run #524 is headless import/smoke/domain evidence only; it does not validate Web export, COOP/COEP hosting, browser storage, audio, PWA cache eviction, or participant usability.

### Failures and limitations
- No CI failure identified in Run #524.
- No Web export was built or launched.
- No browser storage, PWA cache, performance, audio, or inactive-tab behavior was tested in this project.
- No participant-facing build or human result exists.

### Unresolved questions and next step
1. Keep target selection gated on actual participant access and trace-retention requirements.
2. If Web is selected, prototype the default single-threaded export first; only add threads after a measured need.
3. Test browser storage and explicit trace export/delete on actual target browsers; do not infer durability from OS.is_userfs_persistent() alone.
4. Conduct a small consented pilot and measure forecast agreement, first accepted intervention, adaptation, belief revision, comprehension, and enjoyment separately.


### Run #525 — documentation commit verification
The README documentation commit efac05a650ebed806025fe9c0c62b3ad9ac85ecf triggered Run #525 (ID 52051064348). Exact commit-scoped push lookup returned this run after completion.
- Godot 4.8.0 job 160941974747: all 8 steps succeeded; decoded log 101,051 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job 160941975288: all 8 steps succeeded; decoded log 101,683 characters; **871 passed / 0 failed**.
- Both logs contain two expected malformed-JSON negative-fixture parser diagnostics and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning. No actual GDScript runtime error; matching SCRIPT ERROR strings appear in the workflow grep guard.
- URL: https://github.com/airanpaku-commits/main/actions/runs/52051064348.
- This validates the documentation commit through headless import/smoke/domain tests only. It does not validate Web export, single-threaded performance, COOP/COEP configuration, IndexedDB persistence, PWA cache behavior, audio or participant usability.


## Session 190 — browser compatibility and exported-project resource baseline (2026-12-27)

### Research question and hypothesis
Can the Godot 4.8 system requirements define a defensible preliminary browser/device eligibility baseline for a Web pilot? Hypothesis: Safari/WebKit should remain eligible in principle because the exported-project requirements list recent Safari/WebKit browsers, but should be treated as a higher-risk browser because the Web export guide separately documents Safari WebGL 2.0 issues. Published RAM/storage figures are screening baselines for simple projects, not guarantees for this prototype.

### Verified facts
- Godot 4.8 system requirements list recent Firefox/ESR, Chrome/Chromium and Safari/WebKit browsers for exported Web projects. For a simple exported project, the stated minimum is 4 GB RAM on desktop/laptop and 2 GB RAM on mobile, with 150 MB storage. Recommended figures are 8 GB desktop/laptop and 4 GB mobile, with 150 MB storage. The page explicitly warns that actual needs vary with project scope, renderer, viewport resolution, graphics settings and competing applications; it recommends testing on low-end hardware: https://docs.godotengine.org/en/4.8/about/system_requirements.html.
- The Godot 4.8 Web export guide says Godot 4 targets WebGL 2.0 with the Compatibility renderer; Forward+/Mobile are unsupported. It notes Safari has several WebGL 2.0 issues not shared by other browsers and recommends Chromium-based browsers or Firefox if possible: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html.
- These statements describe different levels of evidence, not a reason to assert Safari is unsupported: the system requirements include Safari/WebKit in the broad baseline, while the export guide identifies a browser-specific compatibility risk. Record exact browser and OS versions and validate Safari separately.
- Do not confuse exported-project RAM requirements with the Godot Web editor's higher requirements. The 2 GB mobile / 4 GB desktop figures apply to the simple exported-project baseline.

### Alternatives and rationale
- Exclude Safari/WebKit: reduces the first browser matrix but may unnecessarily exclude participants and overstates the meaning of the export guide's caution.
- Treat all listed browsers as equivalent: ignores the documented Safari WebGL caveat.
- Chosen: keep Safari/WebKit as a candidate with an explicit risk label; if Web is selected, smoke-test Chromium/Firefox first and Safari separately on representative devices. Use RAM/storage values as provisional screening criteria, not guaranteed performance thresholds.

### Exact changes and evidence
- Added this research note to the pilot technical design. A corresponding entry was added to the prototype README and dated devlog.
- No runtime, schema, tests, export preset, or workflow code changed.
- No Web export, browser compatibility test, IndexedDB test, performance measurement, or participant study was run.
- README documentation commit: `1f21228d59ff96c17eec4e6b42563852f47440ae`. Run #526 (ID `52063030111`) completed successfully. Godot 4.8.0 job `160980259352` completed all 8 steps; decoded log 100,972 characters; **871 passed / 0 failed**. Godot 4.4.1 job `160980259640` completed all 8 steps; decoded log 101,683 characters; **871 passed / 0 failed**. Both logs contain two expected malformed-JSON negative-fixture parser diagnostics and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning; no actual GDScript runtime error. Exact commit-scoped push lookup returned #526 after completion. Run URL: https://github.com/airanpaku-commits/main/actions/runs/52063030111.

### Limitations and unresolved questions
- Participant device/browser distribution, recruitment channel, install tolerance and trace-retention expectations remain unknown; deployment target stays unselected.
- Official minimum requirements are a baseline for simple exported projects, not a guarantee for this prototype or any specific device.
- Browser version and device memory have not been measured in this project.

### Next step
If Web is selected, test recent Chromium/Firefox and Safari/WebKit separately. Record browser/OS versions and device RAM; test load/start, input, resize, low-end performance, IndexedDB save/reload/delete, private mode, iframe, inactive-tab resume and trace export. Do not claim compatibility from the requirements table alone.


### Run #527 — README documentation CI verification
The README evidence update commit `a6c2caf98d20230b98ac67fa39d4050ed840503e` triggered Run #527 (ID `52063107969`); exact commit-scoped push lookup returned #527 after completion. Both jobs completed all 8 steps:
- Godot 4.8.0 job `160980486561`: decoded log 100,971 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160980486870`: decoded log 101,762 characters; **871 passed / 0 failed**.
- Both logs contain two expected malformed-JSON negative-fixture parser diagnostics and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning. No actual GDScript runtime error; matching SCRIPT ERROR strings occur only in the workflow grep guard.
- URL: https://github.com/airanpaku-commits/main/actions/runs/52063107969.
- This is headless import/smoke/domain validation of the README commit only. It does not test Web export, WebGL/browser compatibility, IndexedDB, performance or participant usability. The later technical-design and devlog evidence commits do not match the workflow path filter.


## Godot 4.9-dev1 rendering-thread migration watch (2026-12-27)

### Research question and hypothesis
Would Godot's separate rendering thread improve responsiveness of the participant-facing spatial interaction? The potential benefit is most relevant if representative sessions are CPU-bound; this is currently unmeasured, so no benefit is assumed.

### Verified facts and source
Godot's official 4.9-dev1 snapshot, published 2026-12-23, enables the separate rendering thread by default for newly created projects. Existing projects are not changed automatically; developers may opt in manually. The announcement describes overlapping rendering work with other frame work as a potential CPU-bound performance improvement, while identifying known issues tracked as GH-126031 and warning of possible instability/freezes: https://godotengine.org/article/dev-snapshot-godot-4-9-dev-1/.
The official archive still lists 4.8-stable (2026-12-10) as latest stable and 4.9-dev1 (2026-12-23) as development-only: https://godotengine.org/download/archive/.

### Alternatives and rationale
- Enable the setting now: rejected because the project is not migrating to a development snapshot and has no representative frame-time baseline.
- Keep it disabled indefinitely: premature; a later stable release and measured CPU-bound workload may justify testing it.
- Chosen: defer the decision until a stable-version migration is justified; benchmark both modes on representative low-end and typical devices before opting in.

### Exact changes and evidence
- Added a migration watch item to the prototype README and this technical design.
- No runtime, project setting, schema, test, export preset or workflow changes.
- No Godot 4.9 build or rendering-thread benchmark was run.
- Current CI remains headless import, main-scene smoke and domain tests on 4.4.1/4.8.0. These checks cannot establish rendering-thread stability, visual smoothness or input latency.

### Limitations and unresolved questions
- No participant device distribution or low-end hardware baseline is available.
- No measured frame-time distribution, stalls, input latency or freeze rate exists for either mode.
- 4.9-dev1 is pre-release and must not replace the stable CI leg.

### Next step
If/when a stable 4.9 migration is considered, benchmark default and separate-thread modes on representative hardware, capture frame-time percentiles and input latency, and perform interactive freeze/regression checks. Keep the current setting until evidence supports a change.


### Run #528 — rendering-thread watch documentation CI
The README watch-item commit `5c7532363548452f9f01c63bbe0281ce1716be62` triggered Run #528 (ID `52068546423`), and exact commit-scoped push lookup returned the run. Godot 4.8.0 job `160997776539` and Godot 4.4.1 job `160997776972` each completed all 8 steps. Decoded logs were 101,051 and 101,753 characters; both explicitly report **871 passed / 0 failed**. No actual GDScript runtime error was found; the `SCRIPT ERROR` match is only in the workflow grep guard. Both logs include a non-fatal `actions/checkout@v4` Node.js 20 deprecation warning. URL: https://github.com/airanpaku-commits/main/actions/runs/52068546423.
This run validates headless import, main-scene smoke and domain tests for the README documentation commit. It does not validate rendering-thread behavior, Web export, browser compatibility, IndexedDB, performance or participant usability. The subsequent technical-design and devlog commits are outside the workflow push path filter; no separate CI run is claimed for final HEAD.


## 2026-12-27 — Separate researcher playability from participant deployment

The [comparative research protocol v1](comparative-research-protocol-v1.md) is now the next-work priority. The participant target and real-device readiness gate above remain in force. For researcher-only internal testing, provisionally run the existing project on a local desktop (Windows preferred for the researcher's convenience, or another available compatible desktop) using a free existing Godot editor. This is not a participant deployment selection, an export, or proof of compatibility. If equipment is unavailable, progress on baseline/held-out cases and R0/R validation in parallel. Do not stall on repeated unchanged engine/version or platform audits. The first comparative case/condition work must preserve the recorder/consent/scoring invariants.
