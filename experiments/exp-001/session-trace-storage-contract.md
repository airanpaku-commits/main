# Session trace storage contract — Experiment 001 (2026-12-20)

## Status and decision

Partially implemented (Sessions 41–44): consent-gated local save/load, participant-only export serialization, verified deletion of final/temp/backup files, and a recording-consent coordinator exist. Consent UI, platform destination handling, platform validation, and human study are not implemented.

The next engineering boundary is a **consent-first, local-only trace vault** around the already-tested in-memory `SessionEventRecorder`. The recorder remains the authoritative in-memory trace. Persistence is a separate adapter with explicit user actions; it must not become an automatic side effect of recording.

## Question and hypothesis

Can a participant retain and retrieve their own research trace without silently collecting data, leaking evaluator-only information, or risking the in-memory recorder's integrity when storage fails?

Hypothesis: separating recorder, player-owned storage, export, and evaluator records into distinct interfaces makes consent and data-flow invariants testable before any scene integration.

## Data classes and trust boundaries

1. **Player trace (participant-owned):** schema version, opaque session ID, sequence, elapsed time, phase, event type, validated event payloads, and only observations actually exposed to the player. Participant-authored hypothesis/goal text is included only when volunteered or explicitly requested at a phase boundary.
2. **Evaluator record (research-only):** treatment assignment, hidden topology/ground truth, scoring key, and analysis annotations. It is never serialized by `SessionEventRecorder`, passed to the resolver, placed in player snapshots, or included in player export. In prototype/CI fixtures it stays in a separate test harness. A future human study needs a separately governed research-data plan; a local file beside the player trace is not a security boundary.
3. **Transient state:** active trace and temporary serialization buffers remain in memory until the participant explicitly chooses to save.

No name, email, account identifier, voice, free-form chat, device identifier, external telemetry, or model chain-of-thought is collected. Session IDs are opaque, not identity tokens.

## User-visible lifecycle

- **Before recording:** show a concise explanation of what is recorded, why, where it is stored, how to export/delete it, and that declining does not block play. Recording must be opt-in; no consent means no trace is created or persisted.
- **During play:** keep the trace in memory. Do not write each action automatically and do not interrupt unprompted exploration with questionnaires.
- **Save:** a distinct, explicit action after the session. Save only the participant trace; do not save evaluator data. A failed save must leave the in-memory trace intact and report failure without claiming persistence.
- **Export:** a separate explicit action that produces a portable copy of the participant trace only. The user chooses the destination through a platform-appropriate file picker or documented browser download flow. Export must not silently upload or share.
- **Delete:** explicit deletion of the stored trace and any associated temporary files. Report success only after every known file is removed and the storage directory is checked. Deleting a stored copy does not imply deletion of a separately governed research copy; such a copy is out of scope until separately consented and documented.

## Storage design constraints

- Godot persistent application data belongs under `user://`, not `res://`; the latter is project content and may be read-only in exported builds.
- Use one opaque session filename and a versioned JSON envelope. Do not put player-provided text in a filename.
- Write to a temporary sibling file, check open/write/flush/close errors, reopen and parse the staged file, and revalidate it by restoring into a fresh `SessionEventRecorder`. Only then replace the final file using a same-directory rename.
- Treat rename as a staged replacement strategy, **not as a universal crash-atomicity guarantee**. Verify behavior on each target platform; preserve the previous valid file if staging or validation fails. Do not delete the previous file before the replacement has been validated.
- Loading is fail-closed: malformed JSON, unknown schema versions, duplicate IDs, invalid events, or partial files must not partially populate the active recorder. Keep the original in-memory session unchanged.
- Use a narrow storage interface so tests can inject write, flush, read, rename, and delete failures. Avoid coupling the recorder to FileAccess or UI.
- Bound trace size and validate exported content before writing; reject path traversal and arbitrary caller-supplied paths at the storage layer.
- No encryption or anti-tamper claim is made. Local files are accessible to the device owner and potentially to other software running with the same user privileges.

## Required invariants and tests before scene integration

1. No opt-in: no storage write and no export.
2. Explicit save writes only the player trace; evaluator sentinel fields never appear in bytes.
3. Successful save can be loaded into a fresh recorder with identical ordered events.
4. A write/open/flush/close/parse/validation/rename failure returns failure and leaves the active in-memory trace unchanged.
5. A failed replacement preserves the prior valid save.
6. Malformed or truncated input cannot partially replace the active recorder.
7. Export is explicit, contains only the participant trace, and does not mutate the source trace.
8. Delete removes final and temporary files; injected deletion failure is surfaced and not reported as success.
9. Repeated save/export/delete operations are idempotent where meaningful.
10. File names are generated internally; path traversal and arbitrary path injection are rejected.
11. Size limits and schema-version policy are enforced.
12. No storage action mutates WorldState, TopologyGraph, VibrationModel, RNG state, or player-visible simulation output.

## Alternatives considered

- **Auto-save every event:** rejected for v1. It increases write frequency and makes persistence implicit; no crash-recovery requirement has been established.
- **Store evaluator fields in a second local file:** rejected as a false security boundary. The participant's device owner can inspect both files; evaluator data should remain outside the player runtime.
- **Full database/event-sourcing layer:** rejected. One bounded JSON trace per session is sufficient for this single-player experiment.
- **Direct FileAccess calls inside SessionEventRecorder:** rejected because it mixes measurement with consent, filesystem failure handling, and UI.
- **Cloud telemetry or paid hosted storage:** excluded; it creates external cost and privacy obligations without evidence of research value.
- **Design a narrow storage adapter with injectable filesystem operations:** selected because failure behavior and data exclusion can be tested without connecting UI or AI.

## Sources and verified facts

- Godot stable documentation says persistent application data should use `user://`; project resources under `res://` may be read-only in exported builds: https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
- Godot FileAccess documents `flush()` as writing buffered data and notes that close also flushes; frequent flushes can reduce performance: https://docs.godotengine.org/en/4.5/classes/class_fileaccess.html
- Godot 4.4 DirAccess documents `rename_absolute()` and its error return, and says rename overwrites an existing destination when permitted: https://docs.godotengine.org/en/4.4/classes/class_diraccess.html
- These APIs establish available primitives, not a cross-platform guarantee of crash-atomic replacement or secure deletion. Those properties require target-platform tests and must not be assumed.
- Recorder implementation CI is verified by Run #105 (Godot 4.4.1, 236 passed / 0 failed): https://github.com/airanpaku-commits/main/actions/runs/50601762580
- Documentation CI Run #106 is verified separately: https://github.com/airanpaku-commits/main/actions/runs/50607384150

## Exact changes in this design step

- Added this contract.
- Updated Experiment README, Experiment Technical Design, prototype README, and root README with the storage gate and current verified CI distinction.
- Added Session 40 Devlog with repository inspection, Run #106 evidence, research sources, alternatives, limitations and next step.
- No GDScript, scene, recorder, storage, or test code was changed. No local Godot execution was performed.

## Limitations and unresolved questions

- Whether same-directory rename replacement behaves as required on Windows, macOS, Linux, Android and Web exports is untested.
- Godot's Web `user://` uses a browser-managed virtual filesystem; user-controlled export requires a separate browser-specific interaction and cannot be assumed to behave like desktop FileDialog.
- Secure erasure cannot be guaranteed on SSDs, browser storage, backups, or filesystem snapshots. The product can delete known application files and state that limitation accurately.
- Consent wording, retention duration, and any transfer of research copies require a separate protocol before human testing.
- The current recorder schema does not yet include a consent receipt or storage manifest; these should not be added to gameplay events unless needed for auditability.
- No player study has tested whether recording itself changes behavior or whether the proposed export/deletion flow is understandable.

## Next step

Implement a pure `SessionTraceStore` adapter with an injectable filesystem boundary. Start with save/load validation and failure-injection tests; then export/delete. Keep evaluator fixtures outside the adapter. Do not connect the store to the scene until those tests pass. Do not add AI or external services.


## Implementation status — Session 41 (2026-12-20)

A first save/load implementation now exists in prototypes/exp-001-godot/scripts/session_trace_store.gd, backed by local_trace_file_system.gd. Save requires an explicit consent flag, validates a staged JSON file by restoring it into a fresh recorder, constrains the session ID used in the filename, bounds trace size, and uses a backup-assisted replacement sequence. Load returns a newly validated recorder and does not mutate an existing active recorder.

Failure-injection tests cover no-write without consent, save/load equivalence, failed staged replacement preserving the prior valid save, write failure, cleanup after successful restore, and path traversal rejection. Run #110 (https://github.com/airanpaku-commits/main/actions/runs/50618887485) completed successfully on test commit 1cab0d3; decoded job log confirms Godot 4.4.1 and **246 passed / 0 failed**.

This is not the complete storage contract: export and delete are not implemented, and the backup-assisted rename is not a universal crash-atomicity guarantee. No scene integration or human study has been performed.


### Consent boundary clarification — Session 41

The current save_trace(recorder, consent_granted) flag gates disk persistence only. It does not prevent a caller from constructing or appending to an in-memory recorder before consent. Therefore it does not yet implement the full pre-recording opt-in requirement described above. A future session/lifecycle coordinator must gate recorder creation and event capture on recording consent, and must distinguish permission to record from permission to persist/export. Until then, describe this code only as consent-gated persistence, not end-to-end consent management.


## Session 42 — export, deletion, and consent lifecycle gate (2026-12-20)

### Question and hypothesis

What is the smallest safe completion of the participant-owned trace lifecycle after save/load? Hypothesis: export and deletion should be explicit store operations with fail-closed results, while recording consent, persistence consent, and export intent remain separate decisions.

### Verified current implementation

- `SessionTraceStore.save_trace(recorder, consent_granted)` gates disk persistence, but callers can still construct a recorder and append events without recording consent.
- `load_trace` validates into a fresh recorder.
- The store currently has no export or delete operation.
- The current filesystem adapter exposes write/read/rename/remove/exists/directory creation. It does not expose a platform file picker or browser download.
- Run #111 (ID 50619015595) completed successfully for commit `1252ca44a4fe159b40ae567ab8af759f8c11a594`; job `test` and all configured steps succeeded. Decoded log: Godot 4.4.1, **246 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/50619015595. This verifies the current storage implementation/test baseline, not export/delete or a real platform filesystem.

### Decisions

1. **Recording consent** gates recorder creation and event capture. No recorder is created and no trace event is appended when it is declined.
2. **Persistence consent** is separate and is requested only when saving a completed participant trace. Existing save consent must not be described as recording consent.
3. **Export** is an explicit operation that validates the trace and returns a portable participant-only JSON payload. Destination selection/download belongs to a platform adapter/UI; the core store must not silently choose a destination or upload.
4. **Deletion** is explicit and targets the final, temporary, and backup paths for one internally validated session ID. Success is returned only after removal attempts and a final existence check confirm that all known paths are absent. Any failure is surfaced; no secure-erasure guarantee is made.
5. If a backup exists because a prior replacement could not complete, normal save remains blocked for manual recovery. An explicit delete request may remove all three known paths, but must report failure if any remain.
6. Evaluator truth, treatment assignment, scoring keys, and private annotations remain outside the player store and export format.

### Alternatives considered

- One combined consent boolean: rejected because permission to record, persist, and export are different user choices.
- Auto-export after save: rejected because it silently crosses a data boundary and requires platform-specific destination behavior.
- Treating deletion of known files as secure erasure: rejected because filesystem snapshots, backups, SSD behavior, and browser-managed storage are outside the adapter's control.
- Adding cloud storage or paid services: rejected; no demonstrated research value justifies external cost or data transfer.

### Exact changes and experiment steps

- No runtime code or tests changed in this design session.
- This section updates the lifecycle contract and establishes the next implementation/test gate.
- Next implementation should add a lifecycle coordinator that refuses event capture before recording consent, then add export serialization and delete-with-verification to SessionTraceStore with injected failure tests.

### Limitations and unresolved questions

- No consent UI or human-comprehension test exists.
- Browser export requires a browser-specific download bridge; desktop export may use a file dialog. Neither is implemented.
- Deletion can only promise removal of known application files, not secure erasure.
- Actual filesystem failure semantics and crash recovery remain untested on target devices.
- No participant trace has yet been collected in a human study.

### Next step

Implement the consent-gated recording lifecycle coordinator and pure export/delete store operations with failure injection. Keep UI and platform destination selection separate. Verify with CI before scene integration.


## Session 43 — recording-consent gate prototype (2026-12-20)

The first lifecycle coordinator is implemented in `prototypes/exp-001-godot/scripts/session_recording_session.gd`. It refuses to instantiate a recorder when recording consent is false, routes event append through the coordinator only while active, and closes the gate when the session is finished. The test runner adds assertions for denied start/capture, consented start/capture, finish, retained trace, and post-finish rejection. This is not a sandbox: the completed recorder is returned for the separately consented persistence step and can be mutated by a caller holding that reference. No revocation UI or retention policy exists.

Commits: coordinator `967f3a2`; test integration `e58b523`. Commit-scoped Actions lookup for `e58b523` returned no run; tests are pending and no count is claimed. Run #111 (246 passed / 0 failed) remains the last verified baseline and predates this implementation.

Next: obtain a CI run for the test commit and inspect the decoded job log. Then implement export serialization and delete-with-final-existence-verification as separate store operations with failure injection. Keep evaluator-only data outside the store and export.


### Session 43 CI verification

[GitHub Actions Run #113](https://github.com/airanpaku-commits/main/actions/runs/50631720351), triggered for test commit `e58b5230d816727ec8096ea68c3cfdc22f82abd2`, completed successfully. Job `test` and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all completed successfully. Decoded job log reports Godot 4.4.1 and **254 passed / 0 failed** (254 PASS lines, zero FAIL lines). This verifies the coordinator and test-runner changes, not the later documentation-only commits.


## Session 44 — explicit participant export and verified deletion (2026-12-20)

### Question and decision
Can the local trace lifecycle be completed without coupling it to a platform file picker or claiming secure erasure? Add two narrow store operations: export returns a validated participant-only JSON payload after separate export consent; delete attempts the final, temporary and backup paths and returns success only after confirming all are absent. The caller remains responsible for choosing a destination; no upload or sharing occurs.

### Exact changes
- Added `export_trace(recorder, consent_granted)`: validates recorder type, session ID, size and JSON round-trip before returning content, filename and MIME type. It does not write a file or mutate the recorder.
- Added `delete_trace(session_id, consent_granted)`: attempts all three known paths, then independently checks existence. Repeated deletion of an already absent trace is successful; any remaining file is a failure.
- Extended the injected filesystem test double with a targeted delete failure and added tests for separate export/delete consent, participant-only export, source immutability, removal of final/temp/backup, idempotence, and failure reporting/recovery.
- No platform picker, browser download, secure overwrite, or evaluator-data store was added.

### Alternatives
- Platform-specific export UI now: deferred; this API should remain testable and portable.
- Secure deletion claim: rejected; filesystem layers, backups and snapshots prevent such a guarantee.
- Delete only the final JSON: rejected because interrupted replacement may leave temp/backup files.

### Results and limitations
- CI status at implementation time: pending; do not infer success from Run #113 (254 passed / 0 failed), which predates this change.
- The adapter only knows the final, `.tmp`, and `.bak` names for a supplied session ID; it cannot discover arbitrary orphan files.
- Export is a returned string, not a destination write. Browser download and desktop file picker remain unimplemented.
- Consent UI, revocation semantics, retention policy, platform filesystem behavior, and human comprehension testing remain open.

### Next step
Run CI and inspect the decoded log. If verified, design the smallest explicit consent/export/delete UI separately, with clear no-upload wording and no gameplay coupling.
