# Trace Vault UI Contract

Status: design contract; no participant-facing UI or human-comprehension result is claimed.
Date: 2026-12-21

## Purpose and boundary

Trace Vault is an explicit, separate surface for managing research traces. It is not part of the ordinary world interaction loop and must never block, reward, or steer gameplay. Its purpose is to make the data lifecycle legible and controllable, not to add an AI feature.

The current implementation exposes local persistence, participant-only export, and deletion as separate APIs. This UI must preserve those boundaries rather than collapse them into one broad "consent" switch.

## Independent decisions

1. **Recording** — allow this session to capture an in-memory participant trace. Declining means no recorder is created and no event is captured.
2. **Local save** — separately choose whether to write the completed trace to this device. Recording consent does not imply save consent.
3. **Export** — separately authorize generation of a portable participant-only file. Explain that the current export operation returns file content; the UI/platform bridge must ask the user to choose a destination. Export itself does not upload or share.
4. **Delete** — require a separate, explicit confirmation naming the selected trace. Report success only after checking the known application-managed final, temporary, and backup paths.

No option may be preselected. No decision may be inferred from another decision. Declining or dismissing the panel must leave the game usable.

## Required screen information

- A plain-language statement that traces may contain recorded actions, outcomes, forecasts, and session metadata.
- The storage location and retention behavior, once those are actually implemented and verified. Until then show "Not yet configured" rather than inventing a duration or path.
- A clear distinction between "saved on this device" and "exported to a destination you choose".
- An explicit "Export does not upload" statement, paired with a warning that the user may later share the exported file themselves.
- A deletion limitation: deletion attempts to remove known app-managed files; it cannot guarantee secure erasure from backups, snapshots, or storage media.
- The trace identifier and enough metadata to identify the selected trace without exposing evaluator-only data.

## Interaction states

- **Overview**: show trace availability and independent actions; no action has happened.
- **Recording decision**: start only after an affirmative recording choice. Decline returns to Overview without creating a recorder.
- **Save decision**: show only after a completed trace exists; affirmative choice invokes local save. A save failure must be visible and must not be represented as saved.
- **Export decision**: show participant-only fields, destination explanation, and separate confirmation. If the platform destination bridge is unavailable, disable the final export action and explain why; do not silently copy, upload, or save elsewhere.
- **Delete confirmation**: name the trace and explain the limited deletion guarantee. Cancel changes nothing. Confirm invokes deletion; show success only after verified absence. On failure, preserve the trace status as unresolved and show the failure.
- **Error/recovery**: retain enough context to retry or cancel. Never turn an exception into a success message.

## Revocation and retention

Revoking future recording consent stops new capture immediately; it does not silently delete an existing trace. Existing local data remains subject to the separate delete action. A retention duration cannot be promised until a cleanup policy is implemented and tested. The first UI version must not imply automatic expiration.

## Accessibility and comprehension acceptance criteria

- All decisions are keyboard/gamepad navigable and have visible focus.
- Destructive action is not adjacent to the default/primary action without a confirmation step.
- Button labels describe the consequence ("Save on this device", "Prepare export file", "Delete this trace"), not vague verbs ("Continue", "Manage").
- A user can correctly answer, before acting: what is recorded, whether it leaves the device, where export goes, what deletion can and cannot remove, and whether recording implies saving.
- Comprehension must be tested with participants only after explicit study approval. Automated UI tests cannot substitute for that evidence.

## Non-goals

- No AI interpretation, summarization, upload, telemetry, cloud sync, or automatic sharing.
- No automatic save/export after gameplay.
- No secure-erasure claim.
- No assumption that this infrastructure itself advances the novel-experience goal. The actual player-experience hypothesis remains unvalidated.

## Implementation sequence

1. Add a standalone Trace Vault panel/controller, outside the game-world simulation.
2. Test every state transition, declined consent, cancellation, failure, and retry with injected store/platform adapters.
3. Keep the destination adapter unavailable until browser download/desktop picker behavior is implemented for a target platform.
4. Conduct a comprehension study only with explicit approval; record results and negative findings.


## Newly verified implementation prerequisite — trace discovery

A source audit on 2026-12-21 found that the current store supports loading by a caller-supplied session ID, but exposes no API to enumerate saved traces. The injected filesystem contract also has no directory-list operation. Therefore the Overview, selection, export and deletion states above cannot yet identify which saved traces exist; the current contract is not implementable end-to-end using the existing API alone.

Before building the panel, add a bounded trace-discovery operation:

- Extend the filesystem adapter with a directory-entry listing operation; keep it injectable for deterministic tests.
- Accept only direct-child filenames matching the session-ID grammar plus the exact `.json` suffix. Ignore `.tmp`, `.bak`, nested paths, malformed names and unrelated files.
- Treat filenames as candidates, not trusted records: load and validate each candidate through the existing recorder schema before exposing it.
- Return only participant-safe identifiers and approved summary metadata; never expose raw payloads or evaluator-only fields in the overview list.
- Sort results deterministically and define behavior for unreadable, malformed and oversized files (report/skips must be observable; do not silently label invalid files as valid traces).
- Test empty directories, mixed files, invalid IDs, malformed JSON, oversized files, deterministic ordering and filesystem listing failure.

This prerequisite was chosen over writing UI against guessed session IDs: such a UI could not reliably list or delete a participant's saved records and would create a misleading appearance of control. The listing operation must not introduce automatic retention or deletion.


## Session 48 implementation status

The discovery prerequisite is now implemented in the local store. The injected filesystem adapter exposes direct-child listing and file-size inspection. Enumeration is capped at 500 file entries; the local adapter stops after observing the 501st file and reports truncation, and the store refuses an overflowed listing rather than presenting a silently partial overview. Each accepted JSON candidate is limited to 1 MiB and validated through the recorder schema. Valid results expose only session ID, phase, event count and duration. Malformed, unreadable and oversized valid-name candidates are reported separately. This cap bounds directory enumeration and per-file bytes, but does not cap total bytes read across 500 valid files (up to roughly 500 MiB); a smaller aggregate budget may be needed before UI use.

CI for the implementation is pending inspection. No Trace Vault UI, platform destination bridge, retention policy or human comprehension evidence is claimed.


### CI verification — Session 48
The discovery implementation and tests are verified by [Run #125](https://github.com/airanpaku-commits/main/actions/runs/50669649638), commit c96b7a5: Godot 4.4.1, all workflow steps succeeded, decoded job log reports 274 passed / 0 failed. Runs #121–#124 failed because the new test used an inferred local type for a conditional expression whose type was Variant. The focused correction declared safe_summary as Dictionary; Run #125 includes that correction. The failed runs remain part of the history. No UI or human comprehension result is implied.


## Session 49 aggregate scan budget

Trace discovery now has a 16 MiB aggregate candidate-byte ceiling in addition to the 500-entry ceiling and 1 MiB per-file ceiling. Candidate sizes are counted before JSON validation; if the next candidate would exceed the aggregate budget, list_traces() returns an explicit error and no partial trace list. This conservative all-or-nothing behavior avoids presenting an incomplete overview as complete. The limit does not prevent a size-check/read race and is not a security boundary. Implementation: commits 5a29348 and 1ad885f; CI verification is pending in Runs #127 and #128. See [Session 49 devlog](../../devlog/2026-12-21-session-49.md).


### Run #127 code verification
[Run #127](https://github.com/airanpaku-commits/main/actions/runs/50675560023) completed successfully for aggregate-budget code commit 5a293481: Godot 4.4.1, 274 passed / 0 failed in the decoded log. The regression test added in 1ad885f is not covered by Run #127; [Run #128](https://github.com/airanpaku-commits/main/actions/runs/50675568567) is still running and has no verified count yet.


## Session 129 — destination adapter platform gate (2026-12-24)

The Room now has an in-memory participant trace and TraceStore already validates participant-only export behind a separate explicit export-consent argument. That API returns JSON content and a suggested filename; it does not select or write a user destination.

The destination adapter must be selected against an explicit deployment target. Godot 4.4 documents `FileDialog.FILE_MODE_SAVE_FILE`, `ACCESS_FILESYSTEM` and `file_selected(path)` for desktop-style save selection ([4.4 FileDialog docs](https://docs.godotengine.org/en/4.4/classes/class_filedialog.html)). The stable docs warn that sandboxed environments such as Web builds cannot access the host filesystem through FileDialog ([stable FileDialog docs](https://docs.godotengine.org/en/stable/classes/class_filedialog.html)). Current `project.godot` does not declare a deployment target; do not assume desktop-only behavior.

Decision: keep the destination action unavailable until the target is declared and an adapter is tested. Desktop may use FileDialog plus checked FileAccess write. Web requires a browser-download bridge or another explicitly supported route. Both must preserve separate export consent, avoid upload/cloud sync, support cancellation, and report success only after the destination operation completes. See [Session 129](../../devlog/2026-12-24-session-129.md).
