

## Session 58 — CI access recheck (2026-12-21)

The latest commit found was `5a3586c`. The last fully verified workflow remains [Run #144](https://github.com/airanpaku-commits/main/actions/runs/50727963988), confirming Godot 4.4.1 and **289 passed / 0 failed** for code/test commit `0b6675a`; it does not cover current HEAD. The available GitHub connector did not expose repository-wide workflow-run enumeration, and the Actions page/API could not be read through the web reader. Therefore any run after #144, including its job state and test count, remains unverified. No new runtime code or tests were changed in Session 58.

Open/closed issue searches and all-state PR search each returned zero; no issue/PR comments, reviews or inline review comments were available. Discussions status could not be independently refreshed. The main scene still keeps forecasts in scene-local memory; the next implementation gate remains explicit opt-in in-memory recorder integration, with local persistence kept separate. See [Session 58 devlog](devlog/2026-12-21-session-58.md).


## Session 59 — Correcting the experiment phase model (2026-12-21)

The latest Actions run found was [Run #145](https://github.com/airanpaku-commits/main/actions/runs/50735114637): workflow/job and all returned steps succeeded, but the connector returned an empty job-log body, so the exact test count is not verified. The last decoded-log result remains [Run #144](https://github.com/airanpaku-commits/main/actions/runs/50727963988), 289 passed / 0 failed for an earlier code/test commit. Current HEAD is not covered. A code review found that the recorder's phase is fixed and the current UI shows forecasts immediately, conflicting with the intended unprompted-first protocol. The recorder hookup is deferred until an explicit phase-transition event and genuinely unprompted UI phase are designed. See [Session 59](devlog/2026-12-21-session-59.md).


## Session 60 — Recorder phase-transition implementation gate (2026-12-21)

- Rechecked repository main: latest commit at inspection was `4be289e` (documentation-only; “Record final Session 59 Actions result”).
- Latest Actions run that could be enumerated from the prior checkpoint remains [Run #146](https://github.com/airanpaku-commits/main/actions/runs/50751132312), for commit `e2660eb`. Job `test` completed successfully; Checkout, Install Godot, Verify project import, Smoke test main scene and Run domain tests all completed successfully.
- Retrieved and decoded job `156608104879` log. It explicitly reports Godot 4.4.1 and **289 passed / 0 failed**. The log also contains one expected JSON parser error from the deliberately corrupt trace-discovery fixture; the related validation assertions pass and the job exits successfully. This is not a test failure.
- Run #146 tests `e2660eb`, not current HEAD `4be289e`. Commit-specific push-run lookup for current HEAD returned no run. Therefore current HEAD is not CI-verified. No newer repository-wide run listing is available through the connected GitHub actions surface; do not claim #146 is definitively the latest run beyond the available evidence.
- Re-read `session_event_recorder.gd`, `session_recording_session.gd`, `main.gd`, `tests/test_runner.gd` and the phase-transition design. Confirmed the recorder stamps a single mutable phase on all appended events; serialization stores the current phase in the envelope; loading requires every historical event phase to equal that envelope phase. A correct transition therefore needs a schema-aware replay/migration design, not just a setter or one additional event key.
- The live main scene still shows forecast selectors immediately and requires completed forecasts before striking. It is not an unprompted first-contact UI. No runtime code or tests were changed in this session; no local test execution was performed.
- Decision: do not add a superficial phase setter or connect the recorder to the current UI. First design a v3 trace format that preserves each event's historical phase, derives active phase by replaying valid forward-only `phase_changed` events, and migrates v1/v2 traces without relabeling historical events. Then add recorder/session tests before the UI mode split.
- Negative/limiting finding: the existing recorder tests verify static phase behavior and v1→v2 forecast migration, but no phase transition, transition atomicity, historical phase preservation, or mixed-phase JSON round-trip. Engineering CI success does not validate spontaneous discovery or user experience.
- Comment watch: open issue search 0, closed issue search 0, all-state PR search 0. No new issue/PR conversation comments, reviews or inline comments found; no external comment IDs observed. Discussions were last confirmed disabled in Session 59, but this run's repository metadata response did not expose the Discussions flag, so it was not independently re-verified. No interaction with commenters.
- No AI API, paid service, external cost, issue, PR, discussion or public post used.

**Next step:** implement and test the schema-v3 phase transition/replay contract in isolation; keep the player UI and recorder hookup deferred until an actual unprompted exploration mode exists.

## Latest research checkpoint — Session 61

Recorder schema v3 now supports append-only forward phase transitions, preserving historical phase labels and validating mixed-phase replay. Schema v1/v2 remain loadable; v1/v2 records normalize to v3 on export. Phase transitions are consent-gated, and forecast outcomes cannot cross phase boundaries. The current UI still exposes forecast controls at first contact, so the intended unprompted exploration phase is not yet realized. See `experiments/exp-001/phase-transition-design.md` and `devlog/2026-12-21-session-61.md`. Run #154 verifies code/test commit `cf3b5d3` on Godot 4.4.1 with 304 passed / 0 failed; it does not cover later documentation commits or the pending UI phase split. See `devlog/2026-12-21-session-61.md`.


## Latest research checkpoint — Session 62

The vibration panel now starts with forecast controls hidden. Players can strike and inspect observations during `unprompted_exploration`; only an explicit phase-boundary action reveals forecasts and enables comparison in `forecast_trial`. The main-scene regression test covers this sequence. The UI phase is not yet connected to the consented recorder, Holdout Transfer is not implemented, and the world remains a constrained authored fixture. No human-experience claim is made. See [Session 62 devlog](devlog/2026-12-21-session-62.md). CI for the UI/test commits was pending at the time of recording; inspect decoded Actions logs before claiming success.


### Session 62 verification

The first scene-level UI regression run (#159) failed on an invalid test API call (`HBoxContainer.is_hidden()`); the decoded log confirmed a Godot SCRIPT ERROR. The test was corrected to use the `visible` property. [Run #160](https://github.com/airanpaku-commits/main/actions/runs/50780743938) verifies code/test commit `40e6ed2`: Godot 4.4.1, **312 passed / 0 failed**, all workflow steps successful. The result covers the unprompted-first UI and forecast transition assertions, not human discovery or transfer.


## Session 63 — Revalidating the playable affordance boundary (2026-12-21)

Repository-wide Actions enumeration is now available through the GitHub REST workflow-runs endpoint. It returns 162 runs; the newest is [Run #162](https://github.com/airanpaku-commits/main/actions/runs/50780926304), created 2026-12-21T10:31:01Z for documentation commit `daa9fc3`. Its sole `test` job and every step succeeded; the decoded log confirms Godot 4.4.1 and **312 passed / 0 failed**. The current HEAD `06c0290` is a later README-only commit (parent `daa9fc3`), so current HEAD is not the tested SHA. Repository-wide latest-run status is now verified; no later run exists in the returned first page because the API reports 162 total and #162 is newest.

A source-level affordance audit found that the live vibration scene still exposes one strike source, a frequency control, and one cable/weight toggle. `TopologyGraph` accepts only exact-equal port types and caps each node at two connections. `VibrationModel` computes a deterministic strongest-path amplitude using a heuristic frequency response; it does not model phase, time-domain wave propagation, interference, or calibrated material behavior. Therefore a player-authored goal picker now would mostly score a fixed toy configuration, not demonstrate open-ended goal creation. The next gate remains the already documented minimal 2D spatial slice and generic cable-end interaction, with current instrumentation retained only as needed. A goal contract should follow only after players can create materially different topologies and those counterfactuals are legible.

Comment watch: all-state issue and PR searches returned zero; repository metadata confirms Discussions disabled. No external comment/review IDs observed; no replies or reactions. See [Session 63 devlog](devlog/2026-12-21-session-63.md).


### Session 63 CI verification

[Run #163](https://github.com/airanpaku-commits/main/actions/runs/50811440807) verifies the Session 63 documentation commit `7abe4056a5894e323cd4c6cf494cf3c6f9a29db5`. Job `test` and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **312 passed / 0 failed**. This is documentation validation, not a runtime interaction test or human-experience evidence.


### Session 64 — Cable endpoint implementation gate

The next diegetic cable controller must use `PortTopologyGraph`: cable endpoints and the cable-owned internal transfer link are distinct; external attachments are identified and detached by graph-owned `connection_id`. Do not collapse a cable into one `TopologyGraph` node or duplicate compatibility rules in the controller. The controller and spatial scene remain unimplemented. See [diegetic interaction design](experiments/exp-001/diegetic-topology-interaction.md) and [Session 64](devlog/2026-12-21-session-64.md).


## Session 65 — Cable interaction controller (2026-12-21)

Implemented `CableInteractionController` as a thin input adapter over `PortTopologyGraph`. It stores an exact held component/port without changing topology; release delegates to `attach_ports`; cancel is non-mutating; detach delegates the exact graph-issued connection ID to `detach_attachment`. The graph remains the only authority for compatibility, capacity, duplicate prevention, identity and revision.

Added deterministic tests for hold/cancel non-mutation, valid release and single revision increment, incompatible release atomicity, recovery after rejection, a second independent attachment, exact-ID detach, preservation of internal continuity and unrelated attachments, deterministic snapshots, and unknown-ID rejection. This is controller-level engineering progress only: no spatial scene, pointer/touch wiring, player study or evidence of intuitive discovery exists yet.

CI caution: Run #166 verified the controller-file commit `72a96c0` at 312 passed / 0 failed, but ran before test-runner commit `d82e9da`; it does not verify the new controller tests. No result for the test-runner commit was available when Session 65 was recorded. Do not claim the new tests passed until a matching workflow log confirms them. See [Session 65 devlog](../../devlog/2026-12-21-session-65.md) for exact changes, evidence and limitations.


### Session 65 verified CI update

[Run #167](https://github.com/airanpaku-commits/main/actions/runs/50833726648) verifies controller/test commit `d82e9da7a5d05487449d8849844870161fa3c100`: all job steps succeeded; decoded Godot 4.4.1 log confirms **332 passed / 0 failed**, including the new cable interaction controller tests. The later documentation-only commits are not covered by this run. See `devlog/2026-12-21-session-65.md` for exact step results and limitations.


## Session 66 — Spatial integration gate (2026-12-22)

Re-inspection confirms that the Session 65 controller is not yet part of the playable scene. `main.tscn` is still a Control root and `main.gd` still constructs the older `TopologyGraph` with an authored metal→cable→weight setup and a single toggle. The new `CableInteractionController` instead depends on `PortTopologyGraph`; no bridge currently connects that controller to the live vibration experiment. Do not describe the prototype as having diegetic cable manipulation.

The highest-value next step is now a minimal spatial slice that uses one authoritative `PortTopologyGraph` for both rendered cable endpoints and the vibration projection. Preserve the current prediction/observation controls as instrumentation, not as the primary interaction. Before wiring drag input, specify how an already-attached cable end is picked up, moved, cancelled, and released without losing the old connection on a failed attempt. The present controller exposes exact-ID detach but no atomic attachment-move operation; the graph currently exposes attach and detach separately. A naive detach-then-attach would create an intermediate state and can lose a valid connection if the new target is rejected.

Run #167 verifies code/test commit `d82e9da7a5d05487449d8849844870161fa3c100`: all job steps succeeded and the decoded Godot 4.4.1 log reports **332 passed / 0 failed**, including controller assertions. [Run #167](https://github.com/airanpaku-commits/main/actions/runs/50833726648). It does not cover the later documentation HEAD. The connector can retrieve runs for a specified commit but did not provide a repository-wide Actions listing in this session; therefore #167 is the latest directly inspected matching code/test run, not a proven latest repository-wide run.

No runtime changes or local test execution occurred in Session 66. No human evidence of legibility, causal understanding, transfer, agency or enjoyment exists. See [Session 66 devlog](devlog/2026-12-22-session-66.md).


## Session 67 — Atomic cable-end reattachment (2026-12-22)

Implemented graph-level reattachment for an existing physical cable connection. A held endpoint can be rebound to a compatible target while the old connection remains intact until all validation succeeds. Successful moves preserve the graph-issued connection ID and increment revision exactly once; rejected moves leave the snapshot unchanged. Controller tests cover incompatible rejection followed by a successful move, previous endpoint reporting, cable internal continuity and unrelated attachment preservation. This remains model/controller-level behavior: the main scene is still a Control UI and no pointer/touch or spatial interaction has been integrated. The Session 67 code/test commit has no matching Actions run or combined status available yet; do not infer a test count. The last verified run remains #167 (332/0) for earlier commit d82e9da, not this change. See devlog/2026-12-22-session-67.md.


### Session 67 CI verification

Run #173 verifies code/test commit 78b2a019ace0a303900b88edcc3a3b6b39234046. Job test and every listed step succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. The decoded log identifies Godot 4.4.1 and reports **342 passed / 0 failed**. It includes explicit PASS lines for incompatible reattachment preserving the old snapshot, retry, successful move, stable connection ID, one revision increment, previous endpoint reporting, and preservation of cable continuity/unrelated attachment. Later documentation commits are not covered. [Run #173](https://github.com/airanpaku-commits/main/actions/runs/50857379174).


### Session 67 edge-case refinement and CI verification

Same-target reattachment is now explicitly idempotent: it returns a valid unchanged result and does not advance revision. Tests also reject a held endpoint that does not belong to the selected connection and a destination port whose capacity is already occupied, preserving the entire prior snapshot in both cases. [Run #177](https://github.com/airanpaku-commits/main/actions/runs/50857803349) verifies code/test commit b4211ac771367b1d20ea0240792832daaf261267: job test and all steps succeeded; decoded Godot 4.4.1 log reports **348 passed / 0 failed**. New assertions appear as PASS lines. Later documentation commit is not covered.


## Session 68 — Attachment orientation and multi-capacity invariants (2026-12-22)

Added graph/controller regression cases for a connection stored in reverse endpoint order and for duplicate physical pairs on a destination port whose capacity exceeds one. The tests assert that a reverse-oriented reattachment replaces only the correct remote endpoint while preserving cable internal continuity; duplicate pairs are rejected even when spare capacity remains, without changing the full snapshot. The distinct second cable remains attachable to the multi-capacity hub. Code/test commit: [890e2d2](https://github.com/airanpaku-commits/main/commit/890e2d2fc74248c8da07116d4c32610156f2ad59). Actions Run #179 was queued at documentation time; no result or test count is claimed yet. The previous verified run #178 confirms 348/0 for earlier commit 1b83b32, not this test addition. See [Session 68 devlog](devlog/2026-12-22-session-68.md).


### Session 68 verified CI result

[Run #179](https://github.com/airanpaku-commits/main/actions/runs/50868923655) verifies test commit 890e2d2fc74248c8da07116d4c32610156f2ad59. The sole `test` job and every listed step succeeded (Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job). The decoded Godot 4.4.1 log reports **362 passed / 0 failed**. Explicit PASS lines cover reattachment when the held cable endpoint is stored as side B, preservation of internal continuity, duplicate rejection with free capacity, acceptance of a distinct second cable, and duplicate rejection after partial occupancy with unchanged snapshot. A JSON parse error is emitted by the existing deliberately malformed trace fixture; subsequent validation assertions pass and the job exits successfully. Later documentation commits are not covered by Run #179.


## Session 69 — Spatial integration boundary audit (2026-12-22)

Source inspection found that the current Control-based main scene still uses the legacy component-level TopologyGraph and a four-entry component-keyed VIBRATION_NODES table. PortTopologyGraph projects five port-level vertices for the intended room (metal contact, cable end A/B, receiver contact, panel contact), while PortVibrationAdapter requires an explicit physical record for every projected port. Replacing only the edge list would therefore be invalid. The next implementation is a separate spatial-room scene with one authoritative PortTopologyGraph; rendered connections and vibration input must derive from the same projection/revision. No runtime code changed in Session 69. See [Session 69 devlog](devlog/2026-12-22-session-69.md).


## Session 70 — Reconcile Session 69 CI and implementation gate (2026-12-22)

Session 69's final note said Run #180 was queued. A subsequent fetch confirms Run #180 completed successfully for documentation commit `ae0826658a5a64db05b7f2cb86081f6ec2ab4bf2`: job `test` and all eight listed steps succeeded; decoded Godot 4.4.1 log reports **362 passed / 0 failed**. The run does not cover later documentation HEAD `a1bf179260a4267bd2f03038b0cd43c27059daf6`; commit-specific lookup for that HEAD returned no run. The Actions connector available here supports commit-scoped run lookup but not a repository-wide listing, so no claim is made that #180 is the repository-wide latest run.

A source recheck reconfirmed the integration gap: `main.gd` is still a Control UI and its vibration path initializes the legacy component-level `TopologyGraph`; `CableInteractionController` accepts `PortTopologyGraph`; `PortVibrationAdapter` requires an explicit physical record for every projected port. The prior Session 69 decision remains valid. No runtime change or local test was performed in Session 70. The session is a CI-evidence correction and source audit, not implementation progress.

Current next step: create an isolated spatial-room scene with one authoritative `PortTopologyGraph`; derive both cable rendering and vibration adapter input from the same projection/revision; provide explicit port-level physical fixtures; test scene interaction and adapter revision agreement before making it the default scene. Godot 4.8 stable was released 2026-12-10 and is supported; 4.4 is EOL per official release policy. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.


## Session 71 — Latest Actions and spatial integration audit (2026-12-22)

The repository-wide Actions API returned 181 runs. Newest is [Run #181](https://github.com/airanpaku-commits/main/actions/runs/50891166668), completed successfully for SHA `990bc1e275d45f31d6c60ba1fabfa81ef9a6dd4e`. Its `test` job and all eight listed steps succeeded; decoded Godot log reports **362 passed / 0 failed**. This does not verify current main HEAD `75bc3f6c5fbcac00566f71197cd15bb0d6a89acc`, a later documentation commit.

Session 71 re-inspected the actual scripts. The current Control-based `main.gd` still uses legacy component-level `TopologyGraph`; `CableInteractionController` uses `PortTopologyGraph`; `PortVibrationAdapter` requires explicit physical records for every projected port. Keep one authoritative port graph and derive rendering and vibration from the same projection/revision. No runtime code or local tests changed. See [Session 71 devlog](devlog/2026-12-22-session-71.md).

The current Godot policy recommends newest stable Godot 4 and lists 4.8 supported. The displayed table omits 4.4, so do not infer a displayed EOL status for 4.4. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.


## Session 72 — Research direction (2026-12-22)

The research target is player agency and transfer through player-authored changes to a causal substrate, not AI output. Adjacent work now reviewed includes ICLR 2026 mechanic-learning testbed Multiverse Mechanica and IEEE CoG 2024 player-driven emergent narrative. Neither is treated as proof of novelty. The current main scene remains Control-based and the port graph/controller are not yet connected to playable spatial interaction. See [adjacent-work boundary](experiments/exp-001/adjacent-work-boundary.md) and [Session 72](devlog/2026-12-22-session-72.md).


## Session 73 — First spatial causal-topology slice (2026-12-22)

Added an isolated `spatial_room.tscn` and Node2D controller. The room initializes one `PortTopologyGraph` with a source, two-ended cable, receiver and separate panel; attached endpoints can be dragged/re-attached, Escape cancels, and Space triggers a vibration observation. Cable drawing and `PortVibrationAdapter` input derive from the same topology projection and revision. Explicit physical records are fixture assumptions. Added regression assertions for initial topology, revision agreement, endpoint movement, panel observation and atomic rejection at a full port. This is not yet the default scene and has no human playtest evidence. See [Session 73 devlog](devlog/2026-12-22-session-73.md).

Code/test commit [4732d3d](https://github.com/airanpaku-commits/main/commit/4732d3d1951532475c0e31f99c718be38c25f29c). Matching Actions Run #185 was queued at recording time; no result or count is claimed. Run #181 (362/0) tests an earlier SHA and does not verify this implementation.


## CI failure diagnosis and focused correction

Run #185 (ID 50924820714) completed with failure. The test job's setup, checkout, Godot installation, project import and main-scene smoke-test steps succeeded; only Run domain tests failed. Decoded log shows a GDScript parse error in scripts/spatial_room.gd:183: a dictionary .get() result was inferred as Variant while warnings are treated as errors. The dependent test runner then failed to compile. The apparent printed summary 362 passed / 0 failed is not valid evidence for this commit because the spatial-room test script did not compile; the workflow's explicit script-error scan correctly returned exit code 1.

Focused fix: annotate the drawing label as String and convert the dictionary lookup with str(...). Fix commit: https://github.com/airanpaku-commits/main/commit/02583754ea7b0615ae1bd3c7c88c4506fc8cd841. Commit-scoped push-run lookup for this fix returned no run at the time of this update; its test result remains unverified. Do not count the prior 362 lines as passing tests for the spatial implementation.


## Verified correction and player-facing observation update

Run #187 (ID 50924993411) verifies fix commit 02583754ea7b0615ae1bd3c7c88c4506fc8cd841. Job test ID 157202802266 completed success; all eight listed steps succeeded. Decoded log reports Godot 4.4.1 and 371 passed / 0 failed. The earlier parse error is resolved. Run #187 includes the spatial room integration assertions present in commit 4732d3d, but it predates the subsequent observation-text UI/test change.

A further usability audit found a critical gap: Space computed observations and changed only an internal array; the player could not see the resulting qualitative responses. Added visible observation text in the room and a regression assertion that the panel response is displayed. Changes are in script commit 5ed35e9 and test commit 0418c54. No matching Actions run was returned for 0418c54 at the time of this update; this follow-up remains unverified. Do not transfer Run #187's 371/0 result to the newer test commit.


## Final verified CI result for Session 73

[Run #190](https://github.com/airanpaku-commits/main/actions/runs/50925128194) verifies test commit 0418c54714abb2b93d9e4f4b63af5c7d8e031ad7, including the visible observation output and its regression assertion. Job test ID 157203261640 completed success. All eight listed steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded Godot 4.4.1 log reports **372 passed / 0 failed** and contains no script parse/runtime errors. This is the latest matching test run directly inspected; later documentation-only commits are not covered, and no repository-wide Actions enumeration is exposed by the connector.

The first implementation run #185 failed on the strict-typing parse error and was corrected in 0258375; #187 verified that correction at 371/0. A further inspection found observations were computed but not displayed; the visible observation UI and assertion were added before #190. The earlier #185 printed 362/0 count is explicitly not accepted as a successful result because script errors caused the job to fail.

The latest documentation commits follow the tested SHA and have no matching CI result claimed. No default-scene replacement or human pilot occurred.


## Session 74 — Connect the spatial experiment to the application (2026-12-22)

Question: can the new port-topology room be reached from the normal launch path without replacing the existing Experiment 001 UI?

Decision: preserve the existing main scene and add a visible entry button that switches to `res://scenes/spatial_room.tscn`. Add Backspace navigation from the spatial room to `res://scenes/main.tscn`; Escape remains reserved for cancelling a held cable endpoint. This is a low-risk integration seam rather than a default-scene replacement.

Changes:
- `prototypes/exp-001-godot/scripts/main.gd`: adds the spatial-room entry button and scene transition.
- `prototypes/exp-001-godot/scripts/spatial_room.gd`: adds Backspace return navigation and documents it in the on-screen controls.
- `prototypes/exp-001-godot/tests/test_runner.gd`: asserts that the main scene exposes the spatial experiment entry point.

Commits: [8697078](https://github.com/airanpaku-commits/main/commit/86970784fca722ddbbdbbb33ae4c3929c614f7d4), [2997043](https://github.com/airanpaku-commits/main/commit/2997043a86a19874ce539d74f4fdccf05b4dc5dd), [635392e](https://github.com/airanpaku-commits/main/commit/635392ee6b6823b9ab15df51098d0a0e6084cf9b).

Verification: Run #190 (ID 50925128194) was re-inspected: all eight job steps succeeded and its decoded Godot 4.4.1 log reports 372 passed / 0 failed for SHA `0418c547`. It predates these Session 74 code changes. Commit-scoped push-run lookup for `635392e` returned no run at the time of this record; **no Session 74 test count or passing CI claim is made**. No local Godot executable was available through the connected repository tools.

Limitations: the regression currently verifies that the entry button exists and has the expected label; it does not yet exercise the actual scene transition or Backspace return in an end-to-end runtime test. The room remains mouse-oriented. No human playtest, discovery measure, or transfer evidence exists. No paid AI API, external service, public post, issue, PR, Discussion, reply or reaction was used.


### Final Session 74 CI verification

Repository-wide Actions enumeration via the GitHub REST endpoint now shows Run #196 as newest at the final check; it verifies documentation HEAD `80bca32c00fd1fe7f50e4413a401461cba59e441`. Run #196 (ID 50944583405), job `test` ID `157268779229`, completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded log identifies Godot 4.4.1 and reports **373 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/50944583405.

The test commit itself is `635392ee6b6823b9ab15df51098d0a0e6084cf9b`; Run #194 (ID 50944492321), job `157268474935`, independently verifies that exact code/test SHA with all eight steps successful and **373 passed / 0 failed**. Run #195 (ID 50944510490) verifies the intervening spatial-return script commit `2997043a86a19874ce539d74f4fdccf05b4dc5dd`, all eight steps successful, **372 passed / 0 failed**. These logs use Godot 4.4.1.

No Session 74 code/test failure was found. The deliberately malformed JSON trace fixture emits an expected parser diagnostic; its validation assertions pass, and the workflow's script-error guard does not fail. The Node.js 20 deprecation warning remains in cleanup for actions/checkout@v4; it does not fail the run.


## Session 75 — Touch input parity

The spatial experiment accepts first-finger touchscreen press/release through the same cable interaction controller as mouse input. Touch uses larger hit radii; synthetic regression coverage was added. Device-level usability remains unverified. See [Session 75 devlog](devlog/2026-12-22-session-75.md).


## Session 76 — Touch-path verification and interaction audit (2026-12-22)

Run #199 verifies Session 75 test commit `efa81e0d3ff9bf9cf9ae1f52ca4c065c2ede203f`: the sole test job and all eight listed steps succeeded; decoded Godot 4.4.1 log reports **374 passed / 0 failed**, including the synthetic touch-release assertion. The deliberately malformed trace fixture emits a JSON parser diagnostic while its validation assertions pass; it is not a workflow failure. Current documentation HEAD `7561f4d` has no commit-scoped push run, so it is not claimed CI-verified. Source audit: touch press/release reuses the graph-backed controller and refreshes render/vibration projections after valid release, but there is no live drag preview or candidate-target highlight. Synthetic events are not device/usability evidence. No runtime code or tests changed in Session 76. Next: add tested candidate preview and cancellation behavior before a transfer pilot. See [Session 76 devlog](devlog/2026-12-22-session-76.md).


## Session 77 — Verification checkpoint (2026-12-22)

Current main HEAD at inspection was `3c57b031cb2be11b777716a74f65e17142a61d65`; commit-scoped push lookup returned no run for it. Run #199 verifies the preceding Session 75 test SHA `efa81e0d3ff9bf9cf9ae1f52ca4c065c2ede203f`: all eight job steps succeeded and decoded Godot 4.4.1 logs report **374 passed / 0 failed**. This does not verify later documentation commits. The GitHub connector did not expose repository-wide Actions enumeration, so no claim is made that #199 is newest overall. Current task remains a presentation-only drag candidate preview with graph mutation on release. No device-level or human transfer evidence exists. See [Session 77 verification record](devlog/2026-12-22-session-76.md).
## Session 78 — Live drag candidate preview (2026-12-22)

The spatial room now updates a presentation-only candidate port during mouse motion and first-finger touch drag. A tether line follows the pointer and a nearby candidate receives a ring highlight. The held endpoint itself is excluded. Leaving all target radii clears the candidate. The preview does not mutate graph state or decide compatibility; attach/reattach still occurs only on release through `CableInteractionController` and `PortTopologyGraph`.

Commits: `178ad04` (preview state/input/render), `1f9adfe` (candidate/clear/revision assertions), `5bc89f5` (draw-order correction). Run #202 was still in progress at documentation time and checked out `1f9adfe`, not the later draw-order correction. No test count is claimed. No local Godot run or human/device test occurred. See [Session 78 devlog](devlog/2026-12-22-session-78.md).


### Session 78 CI result and boundary

[Run #202](https://github.com/airanpaku-commits/main/actions/runs/50980947732) verifies test commit `1f9adfe40d0c6870fdfda4fdb8b1d1e3e9ba6785`: job `test` ID `157388642999`, all eight steps successful, decoded Godot 4.4.1 log **376 passed / 0 failed**. The two preview assertions explicitly pass: candidate highlight without graph mutation, and clearing when outside all candidate radii without graph mutation. This run predates draw-order correction `5bc89f5` and Escape-cancellation test commit `fb4cbef`; neither later change is covered. The malformed-JSON trace fixture diagnostic is expected and followed by passing validation assertions. Current final HEAD is not CI-verified. The connector exposes commit-scoped runs only, so repository-wide newest-run ordering is unavailable.


## Final preview regression verification — Run #204

Run #204 (ID `50981075057`) verifies test commit `fb4cbef233c42a0b78f3b49a33fa7fe009534ae7`, whose parent includes the rendering-order correction `5bc89f5`. Job `test` ID `157389064538` completed success. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded log identifies Godot 4.4.1 and **378 passed / 0 failed**. Explicit PASS lines cover candidate highlight without topology mutation, candidate clearing outside all target radii without topology mutation, and Escape clearing both preview and held state without topology mutation. URL: https://github.com/airanpaku-commits/main/actions/runs/50981075057.

Run #202 remains useful evidence for the initial preview tests at 376/0, but #204 supersedes it for the complete preview/cancel behavior. The intentional malformed-JSON trace fixture diagnostic and checkout Node.js 20 deprecation warning are non-fatal; the workflow completed successfully. No failure remains in the preview test path.

Boundary: #204 verifies the runtime/test SHA `fb4cbef`. Documentation commits after it are not covered by this run. The GitHub connector has no repository-wide Actions-list action in this session; the newest repository-wide run cannot be independently enumerated. Current documentation HEAD is therefore not claimed CI-verified, though no runtime code changed after the tested SHA.

## Session 79 — Research boundary update (2026-12-22)

The adjacent-work review now includes CHI 2026 *Player Discretion is Advised*. The project does not claim novelty for player authorship or rule-changing play. Its narrower hypothesis is spatial causal-network rewiring with immediate observation and unaided transfer to a held-out topology. This remains unproven. A formative pilot protocol and falsification criteria are documented in [the adjacent-work boundary](experiments/exp-001/adjacent-work-boundary.md). No participants or runtime tests were run in Session 79.

Run #204 verifies test SHA fb4cbef with 378 passed / 0 failed on Godot 4.4.1; it predates the current documentation-only HEAD. See [Session 79 devlog](devlog/2026-12-22-session-79.md).


## Session 80 — Causal mechanic learning boundary (2026-12-22)

Reviewed *Multiverse Mechanica* (ICLR): causal DAGs, counterfactual mechanic formalization and a playable testbed for model mechanic-learning are established. The remaining human-facing hypothesis is spatial causal intervention, immediate observation and unaided transfer to a non-isomorphic held-out topology. This is unproven, not a novelty claim. No runtime code or participant study in this session. Latest repository-wide Run #205: all eight steps successful; decoded Godot 4.4.1 log 378 passed / 0 failed on SHA 1cca2cd; current documentation HEAD is later and not covered. [Run #205](https://github.com/airanpaku-commits/main/actions/runs/50990263698). See [Session 80](devlog/2026-12-22-session-80.md) and [adjacent-work boundary](experiments/exp-001/adjacent-work-boundary.md).


## Session 81 — Held-out transfer task specification (2026-12-22)

A concrete non-isomorphic transfer task is now specified in [`held-out-transfer-task.md`](experiments/exp-001/held-out-transfer-task.md). Topology A is a source–cable–receiver chain; B uses a three-contact junction, a decoy branch, a second cable and a suspended target. The transferable relation is reciprocal path continuity, not an object-pair recipe. This is a design artifact only: no held-out scene, evaluator, participant session or human result exists yet. The latest inspected decoded CI evidence remains Run #205 (378/0) for runtime/test SHA `1cca2cd`; it does not verify this documentation-only change or current HEAD. See `devlog/2026-12-22-session-81.md`.


## Session 82 — Held-out topology B model slice (2026-12-22)

A first model-only B fixture has been added: a three-contact junction, a decoy resonator on an isolated contact, a second cable with one free end, and a suspended target. Generic graph registration/attachment and the existing vibration adapter/model are reused; no component-name rule was added to the graph or vibration engine. The test runner now covers initial disconnection, target activation after a player-like attachment, reverse propagation, and a decoy negative control.

The implementation is not a playable room and does not demonstrate human transfer. CI for the implementation commit is not yet discoverable through the commit-scoped Actions lookup; no pass count is claimed. See [Session 82 devlog](devlog/2026-12-22-session-82.md).


### Session 82 CI verification

[Run #209](https://github.com/airanpaku-commits/main/actions/runs/51021815364) verifies held-out topology fixture/test commit `56db791257d8e6958bae9ea83df127fee3129514`: Godot 4.4.1, all eight workflow steps succeeded, and decoded log reports **390 passed / 0 failed**. The 12 added assertions cover B construction, graph shape, decoy/target isolation, generic attachment, target response and reverse propagation. This is model-level evidence only; B is not yet a playable scene and no participant transfer is claimed. See [Session 82](devlog/2026-12-22-session-82.md).

## Session 83 — Playable held-out topology B (2026-12-22)

Topology B is now exposed from the experiment menu as a separate room. It reuses the data-defined held-out fixture, the same port graph/controller and vibration adapter as topology A, and derives rendered and vibration state from one graph projection/revision. The first room version exposed a triviality: the only free compatible endpoint was the target, so the player had no meaningful alternative. The junction's decoy contact now has capacity two, allowing a cable to be attached there as a plausible wrong route; the decoy responds while the suspended target remains silent. Reattaching the same cable endpoint to the target is intended to reverse that observation. This design change is not yet CI-verified.

Commits: `7591af9` (room script), `2c068a4` (scene), `946f8eb` (menu entry), `3bf939e` (scene regression tests), `c990ded` (fixture parameter reuse), `5e15e31` (port-position string correction), `d3bfe3d` (alternate port capacity), `e3495fe` (endpoint reattachment helper), `23f5828` (alternate-route tests), `6f2c7b0` (duplicate test-local variable correction).

CI evidence:
- Run #215 (ID 51033785089) and #216 (ID 51033790857) both failed during domain-test script loading because the first room script had over-escaped JSON port-position keys. The decoded #215 log identifies `held_out_room.gd:10`; the dependent test-runner parse errors were cascading. No test count is valid for those runs.
- Run #218 (ID 51033909055) verifies the corrected first room version through commit `5e15e31`: all eight steps succeeded; decoded Godot 4.4.1 log reports **401 passed / 0 failed**. It does not cover the later alternate-route capacity/helper/test changes.
- Run #221 (ID 51034136046), for the alternate-route test commit `23f5828`, failed before executing tests because `test_runner.gd:220` declared `attached` twice in the same function. Focused correction is `6f2c7b0`. No passing result is claimed for the current HEAD; a matching run has not yet been returned.

Limitations: B is mouse-only in this implementation; no touch-device check, prediction-before-intervention capture, participant-blind evaluator in the live room, or human study exists. Physical values remain authored fixtures and vibration remains a qualitative strongest-path heuristic. No novelty, unaided transfer, or user-experience claim is supported.

Next: verify CI for `6f2c7b0`; fix any further failures; add touch parity and prediction capture without exposing evaluator IDs; conduct a dry-run usability inspection before recruiting. No paid AI API, external cost, public post, issue, PR, Discussion, reply, or reaction was used.


### Session 83 final CI verification

[Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483) verifies the alternate-route code/test commit `6f2c7b0e2b150fb992df5143265644717f9cfe3b`. Job `test` ID `157565947522` completed successfully; all eight listed steps succeeded. The decoded Godot 4.4.1 log reports **404 passed / 0 failed**. Explicit PASS lines cover the B scene loading, eight-port/five-link initial topology, generic adapter, decoy route activating the decoy while the target stays silent, reattaching the same endpoint to the target, target response, and decoy silence after transfer. The intentionally malformed JSON trace fixture still emits its expected parser diagnostic; its validation tests pass and the workflow's script-error guard does not fail.

This verifies the code/test SHA, not the later documentation-only HEAD. The connected Actions surface only offers commit-scoped run lookup in this session, so repository-wide newest-run ordering is not independently established.


## Session 86 — B trial event chronology (2026-12-22)

Fixed a contradiction in the event recorder: B predictions are committed in `forecast_trial`, but their outcomes must be revealed only after the participant intervenes in `holdout_transfer`. The recorder now permits a later-phase reveal while retaining earlier-forecast reference, exact target matching, one-time reveal and ordered replay checks. The regression covers the cross-phase sequence and schema-v3 round-trip. This does not mean the B room is yet integrated with prediction capture or consented recording; recruitment remains closed. See [Session 86 devlog](devlog/2026-12-22-session-86.md). CI for the correction was pending at documentation time.


### Session 86 verification update

[Run #229](https://github.com/airanpaku-commits/main/actions/runs/51069022298) verifies the recorder/test fix at **405 passed / 0 failed** on Godot 4.4.1; all eight job steps succeeded. [Run #230](https://github.com/airanpaku-commits/main/actions/runs/51069158907) verifies the subsequent documentation commit with the same result. Runs #227 and #228 failed on the incomplete intermediate change (403/1 and 402/3 respectively); the final guard/index removal is what passed. See [Session 86](devlog/2026-12-22-session-86.md).


### Latest Session 86 Actions check

[Run #231](https://github.com/airanpaku-commits/main/actions/runs/51069361623) is the newest repository-wide run inspected: Godot 4.4.1, all eight steps successful, **405 passed / 0 failed** on `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`. Current documentation HEAD is later and is not claimed CI-verified. See [Session 86](devlog/2026-12-22-session-86.md).


## Session 87 — B trial coordinator boundary (2026-12-22)

The B room remains a playable graph-intervention scene, not a measured transfer trial. Added a three-part design boundary: participant room (public interaction/observations only), coordinator (consent, phase order, forecast lock and event chronology), and evaluator (hidden target key scored only after completion). The boundary is architectural, not a same-process security sandbox. Recording remains default-deny; local persistence and export require separate affirmative choices. The detailed state machine, event payloads, synthetic test matrix and integration sequence are in [the B trial coordinator contract](experiments/exp-001/b-trial-coordinator-contract.md) and [Session 87 devlog](devlog/2026-12-22-session-87.md).

Session 87 changed documentation only; no coordinator code or tests were added. Run #231 remains the latest repository-wide Actions run documented and rechecked at Session 87 inspection: Godot 4.4.1, 405 passed / 0 failed on SHA `6f8e8ee`; it does not verify Session 87 documents or current HEAD. The Actions connector did not provide a repository-wide run-list action in this run. Recruitment remains closed.


## Session 88 — B room boundary audit (2026-12-23)

The Session 87 coordinator remains a design contract only. Source inspection found that `HeldOutRoom` still builds the fixture directly, uses semantic component IDs, and hardcodes the strike source; evaluator-oriented source/target/decoy metadata is still coupled to fixture construction. The next step is therefore to split participant-safe room data from the evaluator key before adding orchestration. A coordinator built on the current room would not establish the intended boundary. See [Session 88 devlog](devlog/2026-12-23-session-88.md).

Run #231 was rechecked: all eight job steps succeeded and the decoded Godot 4.4.1 log reports **405 passed / 0 failed** for SHA `6f8e8ee`. Current HEAD is later and is not CI-verified; commit-scoped lookup returned no run. No runtime changes or new tests were made in Session 88. Recruitment remains closed.


## Session 89 — Participant/evaluator boundary specification (2026-12-23)

A source-level audit confirms that B's room still receives a combined fixture result containing graph/physical data plus semantic source/target/decoy identifiers; it hardcodes the strike source as source_block/contact. Existing B tests exercise the fixture/model, while the generic export sentinel test does not inject evaluator-only data through the real B construction path. Do not add a coordinator on top of this API yet. First split a participant-only room definition (neutral object/port IDs and public strike source) from a separate evaluator key; then test the actual room API, participant events and serialized export for absence of an evaluator-only sentinel. See devlog/2026-12-23-session-89.md and experiments/exp-001/b-trial-coordinator-contract.md.

Run #231 was rechecked: job test and all eight steps succeeded; decoded Godot 4.4.1 log reports 405 passed / 0 failed for SHA 6f8e8ee2c4fcca640c635c9ebb3258326d4b25df. Current HEAD f808b453948bc4afc5d5ba9d0197023c0350533f has no commit-scoped push/schedule run. The connected Actions surface did not expose repository-wide run enumeration, so #231 is not asserted to be globally newest in this check. No runtime changes or tests were made; no new test count is claimed. Recruitment remains closed.


## Session 90 — Revalidating the B-trial boundary (2026-12-23)

B remains a playable graph-intervention room, not a valid measured transfer trial. The fixture still returns graph/physical data together with evaluator-oriented source/target/decoy IDs; the room uses semantic IDs and hardcodes its strike source. It does not integrate forecast, consent, event recording or trace storage. Keep coordinator integration blocked until the fixture/room boundary is split and the actual B export is tested with an evaluator-only sentinel. See [Session 90 devlog](devlog/2026-12-23-session-90.md).

Run #231 was rechecked: all eight job steps succeeded; decoded Godot 4.4.1 log reports **405 passed / 0 failed** on SHA `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`. Current HEAD `f9bd5d7c5dd4f24e06d6c9cba3750b21e9189f2d` has no commit-scoped push/schedule run. The Actions connector does not expose repository-wide run enumeration; #231 is the latest directly rechecked relevant run, not a proven global latest. Session 90 changed documentation only; no runtime tests or new count are claimed. Recruitment remains closed.


## Session 91 — Public evaluator boundary (2026-12-23)

A new deployment-level constraint was identified: because this repository is public, evaluator ground truth cannot be kept secret by moving it into a separate committed file, resource, or class. Opaque IDs reduce accidental semantic leakage but do not protect a public client from source inspection. The next design is therefore a participant runtime with no evaluator role mapping, plus a separately controlled offline evaluator whose ground truth is not included in the public repository or participant package. Committed expected outcomes are public regression data, not blind hold-outs. The B fixture/room split and coordinator remain unimplemented; no runtime tests or new CI were run in Session 91. See [Session 91 devlog](devlog/2026-12-23-session-91.md).

Repository-wide Actions enumeration returned 231 runs; latest is [Run #231](https://github.com/airanpaku-commits/main/actions/runs/51069361623). All eight job steps succeeded; decoded Godot 4.4.1 log reports **405 passed / 0 failed** for SHA 6f8e8ee. Current HEAD 5763239 is not covered. Issues=0, PRs=0, Discussions disabled. Recruitment remains closed.


## Session 92 — B trial boundary revalidation (2026-12-23)

Rechecked the current implementation after Session 91: the participant/evaluator split remains design-only. `HeldOutTransferFixture.build()` still returns graph/physical data and evaluator-semantic source/target/decoy fields together; `HeldOutRoom` consumes that combined result and hardcodes the source. The B room still lacks an integrated forecast/consent/event/export lifecycle. No cosmetic key-file split can make public ground truth secret.

[Run #231](https://github.com/airanpaku-commits/main/actions/runs/51069361623) remains the newest repository-wide Actions run returned by GitHub (231 total). All eight steps succeeded; decoded Godot 4.4.1 log reports **405 passed / 0 failed** for SHA `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`. It does not verify current HEAD `b870784...`. Session 92 made no runtime/test changes and triggered no CI. No new test count is claimed. See [Session 92 devlog](devlog/2026-12-23-session-92.md). Recruitment remains closed.


## Session 93 — Participant B API boundary re-audit (2026-12-23)

A more precise source audit corrects prior shorthand: `HeldOutRoom._ready()` receives the combined `HeldOutTransferFixture.build()` Dictionary locally, but only retains its graph and physical-node fields; it does not store the target/decoy/source metadata fields. The coupling concern remains because the public fixture returns all fields together, and `held_out_room.gd` still contains semantic component/port identifiers and hardcodes `source_block/contact` in `strike()`. The public repository/client source cannot provide a secret evaluator boundary.

The recorder validates event shape and chronology, while `SessionTraceStore.export_trace()` serializes and revalidates the recorder; neither can infer whether arbitrary observation `content` contains evaluator cues. The event producer therefore needs an explicit participant-safe allowlist. Next: add a participant-only room definition, refactor the room to consume it, retain combined expected answers only as public non-blind regression fixtures, and test the actual B room → recorder → JSON export path with a test-only evaluator sentinel.

Run #231 was re-inspected: all eight job steps succeeded; decoded Godot 4.4.1 log reports 405 passed / 0 failed for SHA `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`. Current HEAD `96b6dc18d0408b09c53d871f80e68a2cd735018a` has no commit-scoped push or schedule run. This session changed documentation only; no new test count or current-HEAD CI success is claimed. See [Session 93 devlog](devlog/2026-12-23-session-93.md).


## Session 95 — Runtime boundary and CI re-verification (2026-12-23)

Rechecked the default-branch HEAD and Actions before further work. HEAD is `b2825f43f69da3f9f3f4e6addddc2f7ba6dd5884`; its commit-scoped push lookup returns no run. The latest verified code/test run found in the recent commit history is [Run #236](https://github.com/airanpaku-commits/main/actions/runs/51175366316), for `f7ca64c`, not current HEAD. Its `test` job completed all eight steps and the decoded 56,737-character log reports Godot 4.4.1, **410 passed / 0 failed**. The malformed-JSON diagnostic is an expected negative fixture in trace discovery; no GDScript script-error guard was triggered. Earlier Run #232 on `2a2a5bb` failed to parse because `HeldOutTransferFixture.build_participant_definition()` was missing; its printed 393/0 is not a valid pass because the script-error guard exited 1.

Source audit: `build_participant_definition()` does not construct a separately anonymized graph. It calls the full `build()` fixture and returns the same graph, physical-node dictionary and semantic `source_vertex`, while omitting target/decoy/free-cable metadata keys. `HeldOutRoom` still contains semantic component/port IDs in position/label maps. This is API-field minimization, not evaluator secrecy or opaque participant identity. The event recorder validates event type/field names and chronology, but accepts arbitrary `observation_exposed.content`; the export path revalidates structure, not semantic safety. No runtime changes or new tests were made in Session 95. Next: design a separate participant graph with opaque runtime IDs, then connect actual B-room interactions to a consent-gated event producer that emits only participant-visible observations and opaque action categories; verify parsed JSON against a test-only sentinel. Keep real evaluator ground truth outside this public repository.

Issue/PR scan since checkpoint: open issues 0, closed issues 0, all-state PRs 0; therefore no new issue comments, PR conversation comments, reviews or inline review comments were available to inspect. Discussions capability/access remains unverified. No replies or reactions.

## Session 96 — End-to-end boundary audit (2026-12-23)

### Question
Does the public participant definition, B room, recorder and exporter together enforce an evaluator-safe participant trace?

### Verified current repository and Actions state
- Default branch is main; repository visibility is public. Current HEAD is 04d1e811ba32edab88855090535f79ee50825c72 (Session 95 devlog).
- Commit-scoped Actions lookups for current HEAD returned no push or schedule runs. Current HEAD has no verified CI result in this inspection.
- Re-fetched [Run #236](https://github.com/airanpaku-commits/main/actions/runs/51175366316), job test ID 158055634903, for code/test SHA f7ca64c357784f06db50ed29f9c9fa718cee6fb6. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length 56,737 characters; Godot 4.4.1; final summary **410 passed / 0 failed**. The log contains the text SCRIPT ERROR only in the workflow shell guard's grep expression; no actual SCRIPT ERROR: diagnostic was found in the captured job log. This run does not verify current HEAD.
- GitHub repository scan: open issues 0, closed issues 0, all-state PRs 0. No targets exist for fetching new conversation comments, reviews or inline comments. Discussions capability/access remains unverified because repository metadata does not expose it and no Discussions listing action was available. No replies or reactions.

### Source facts verified at current HEAD
- HeldOutTransferFixture.build_participant_definition() calls the combined public build(), then returns the same graph object, physical-node dictionary and semantic source_vertex. It is explicitly API-field minimization, not a separate anonymous participant graph.
- HeldOutRoom consumes that definition, but its source still contains semantic component/port IDs in PORT_POSITIONS, semantic labels in LABELS, and uses the fixture's semantic source vertex when striking. The rendered observation text is derived from those semantic labels.
- SessionEventRecorder._validate_payload() rejects unknown payload keys. For observation_exposed, it checks that observation_id is a String and that content exists; it does not constrain the type, vocabulary, length, or participant visibility of content. Other free-text fields are similarly producer-controlled.
- SessionTraceStore.export_trace() serializes the recorder and validates structural round-trip equality. It does not sanitize semantic content or know evaluator-only values.
- The existing export sentinel assertion uses a manually constructed recorder trace and checks that evaluator_secret is absent. It does not pass a sentinel through B fixture construction, actual room interactions, a consented recording lifecycle, and the actual exported JSON. It is not an end-to-end B leakage test.
- The B room's current strike() and cable reattachment methods are not connected to SessionRecordingSession; consent/forecast gating and real action/observation capture remain outside this scene.

### Hypothesis and alternatives
Hypothesis: the smallest useful next boundary is a participant-facing event producer that accepts typed, already-visible observation records and opaque participant IDs, rather than letting room code pass arbitrary strings and fixture-derived identifiers into the recorder.

Alternatives:
1. Tighten recorder schema alone — rejected as insufficient: a structurally valid string can still carry evaluator cues, and the recorder cannot infer what the participant actually saw.
2. Search/replace semantic IDs — rejected: source and public fixture remain inspectable, and labels can leak roles.
3. Introduce the coordinator immediately — rejected: the live room does not yet emit a trustworthy participant event stream.
4. First define a room event interface and producer-side allowlist; then integrate consent/forecast lifecycle and inspect actual exported JSON — selected.

### Changes and test results
- No runtime code changed and no tests were added or run in this session. This is a source and CI audit, not an implementation session.
- No test count is claimed for current HEAD. The 410/0 result belongs only to the earlier code/test SHA named above.
- No CI failure required a fix. The previous failure history remains unchanged.

### Limitations and unresolved questions
- The public repository and client cannot contain a secret blind evaluator key. Real ground truth for any blind pilot must be separately controlled outside this repository and participant package.
- An allowlist can prevent accidental field/content leakage only if the producer is the sole path into the recorder; direct recorder access remains a bypass unless ownership is constrained.
- A same-process GDScript boundary is not a security sandbox against source inspection, globals or captured references.
- The room is still mouse-oriented; touch behavior, target sizing and discoverability have not been tested.
- No participant data, unaided transfer, causal understanding, agency, novelty or enjoyment evidence exists. Recruitment remains closed.

### Next step
Implement a small typed participant-event producer with explicit event variants: action attempt, action resolution and observation shown. It should accept only neutral room object IDs and the exact display text/value actually shown; no fixture Dictionary, evaluator object, target/decoy role, or arbitrary metadata. Connect B room actions to this producer behind the existing explicit-consent session lifecycle. Add an end-to-end test that injects a unique evaluator sentinel into evaluator-only fixture metadata, performs both decoy and target interactions through the actual room path, exports and parses the JSON, then proves (a) the sentinel and semantic role keys are absent, (b) event order and revisions are preserved, and (c) denied consent produces no trace. Keep real blind ground truth outside the public repository.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## Session 97 — Typed participant event vocabulary (2026-12-23)

A first narrow producer boundary was added after the Session 96 audit. `ParticipantEventProducer` accepts only two action intents (`reattach_cable`, `strike`), neutral participant IDs (`object_01`–`object_08`), fixed rejection categories, and qualitative intensity tokens. It maps these typed values into the existing `SessionRecordingSession`; arbitrary room text, fixture dictionaries, semantic component names and evaluator roles are not accepted by this API.

This is deliberately a vocabulary/accidental-leakage boundary, not a security boundary. The room is not yet wired to this producer, the recorder remains independently callable, and same-process source remains inspectable. It does not yet prove that a recorded observation was actually displayed to the participant. The producer is therefore not yet the sole path into recording.

The regression test exercises accepted action/resolve/observation events, rejects semantic intent/IDs and free-form observation values, checks rejected input does not append events, and checks that a session without recording consent cannot capture events. The test uses a synthetic recorder session in the transfer phase; it is not a full B-room forecast/consent lifecycle test.

Implementation commits:
- `b7a42992b515345d777a3ced5c1fd48d781c1a30` — add producer.
- `54c8078e5870840049fac58cfadcd8357d175cfc` — add producer regression tests.
- `7150ff24da2b832bc9548609b3dbf12ab34c771d` — explicit integer typing in test.

At documentation time, commit-scoped push lookup for the latest test commit returned no Actions run. No new test count or CI success is claimed. The last verified run remains #240: 410 passed / 0 failed on SHA `8888b74e6531fb487ca83a1040de603643b019bf`, all eight job steps successful. The new producer tests are not covered by that run.

Next: verify CI for this change; then connect the producer to actual B-room interactions through the forecast-first recording lifecycle. Add an end-to-end test through actual room construction, both alternate routes, recorder, JSON export and parsed sentinel checks. The current producer is only an incremental boundary, not completion of that requirement.


### Session 99 — Independent participant topology

The B room now constructs an independent participant graph with neutral IDs instead of reusing the evaluator graph. Room labels/layout and endpoint selection use those IDs, and regression tests check object-instance independence and absence of evaluator-semantic component IDs. This is cue minimization only, not secrecy. Topology equivalence automation and live room → producer → consented recorder → JSON export remain outstanding. See [Session 99 devlog](devlog/2026-12-23-session-99.md). CI for the new code/test SHA was pending; the previous 420/0 result does not verify this change.


### Session 99 CI follow-up — verified code/test result

[Run #249](https://github.com/airanpaku-commits/main/actions/runs/51237254052), job `test` ID `158264795849`, verifies test commit `3e0de7b40882d84c33d22ecaad6fde3542f7c1d3`. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length: 58,208 characters. Godot 4.4.1. Final summary: **423 passed / 0 failed**. New assertions for participant-only definition, neutral identifiers and absence of evaluator-semantic IDs appear as PASS lines. No actual GDScript parse/runtime error was found; the only SCRIPT ERROR string is in the workflow shell guard's grep expression. The malformed-JSON diagnostic remains an expected negative trace-discovery fixture and its validation tests pass.

Two intermediate push runs are retained as real failures, not hidden:
- [Run #247](https://github.com/airanpaku-commits/main/actions/runs/51237212339), testing the fixture-only commit, reached domain tests and reported **416 passed / 4 failed** because the evaluator-facing room/tests still addressed semantic IDs after the participant builder had switched to opaque IDs.
- [Run #248](https://github.com/airanpaku-commits/main/actions/runs/51237233231), testing the room update before the test update, had the same four stale test expectations (**416/4**).
- Updating the room regression expectations in `3e0de7b` produced Run #249 at **423/0**. No production behavior was reverted; the failures exposed staged cross-file compatibility during the three sequential pushes.

Run #249 verifies the code/test SHA, not subsequent documentation commits. Latest documentation-triggered Run #250 was still in progress at the time of this entry; no conclusion is claimed for it.

### Session 100 — Participant topology equivalence

Added a mapping-based regression between the independently constructed evaluator and participant graphs. It checks mapped port constraints, internal and external connectivity/couplings, edge count and physical-node coverage. This detects declaration drift but is not a complete behavioral-equivalence proof. Test commit `91ed05c` triggered Run #252, which was queued at documentation time; no passing count is claimed. Latest prior verified baseline: Run #251, **423 passed / 0 failed** on an earlier SHA. See [Session 100 devlog](devlog/2026-12-23-session-100.md).

### Session 100 CI failure and focused correction

Run #252 [failed](https://github.com/airanpaku-commits/main/actions/runs/51246667877), job `test` ID `158295798398`, on test commit `91ed05ca82c7929cdfde1712c8acb39d542a4cba`. All setup/import/smoke steps succeeded; the domain-test step failed during script loading. Decoded 22,788-character log identifies two strict-typing parse errors: Godot could not infer the types of `components_equivalent` and `attachments_equivalent`. The job's exit code was 1; **no test summary was produced and zero tests are counted as passing for this commit**. This was a test-code typing defect, not a failed topology assertion.

Focused correction commit `a749f5b819ef0b4060b72df9438b9c254226f9c7` explicitly annotates both variables as `bool`. Its commit-scoped push lookup had not returned a run at the time of this update. The correction is therefore **not yet CI-verified**. The earlier 423/0 baseline remains unrelated to this test addition.

### Session 100 verification checkpoint (2026-12-23 04:26Z)

The corrected test commit `a749f5b819ef0b4060b72df9438b9c254226f9c7` now has [Run #254](https://github.com/airanpaku-commits/main/actions/runs/51246795984), ID `51246795984`. Its job `test` ID `158296212014` is in progress. At the latest step inspection, Set up job had succeeded and Checkout was in progress; Install Godot, import, smoke test and domain tests had not yet completed. No decoded log was available, so no result or count is claimed. Current documentation HEAD is `b162013626770f6f2f6f73b1b28433284ba75b55`; Run #254 tests the corrected code/test commit, not these later documentation-only commits.



## Session 100 follow-up — mapped behavior, not just structure

The independent participant topology now has a regression that checks one actual deterministic intervention, not only matching declarations. It connects the mapped free cable endpoint to the mapped target, runs the shared vibration adapter/model in both graphs, and compares each mapped port's detection and qualitative intensity.

[Run #257](https://github.com/airanpaku-commits/main/actions/runs/51256006210) verifies commit d4c7dff8d7b86d4276ac680c8698ecf31ac1f107: all eight steps succeeded; decoded Godot 4.4.1 log reports **431 passed / 0 failed**. This is a narrow deterministic equivalence case, not proof of general equivalence or human learning. No participant study has been run.


### Session 101 CI verification (2026-12-23 06:32Z)

[Run #259](https://github.com/airanpaku-commits/main/actions/runs/51266582850) verifies code/test commit 57a7b68eab63da43ed299ce12d58dd9df5bb65c9. Job test ID 158361057313 completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded Godot 4.4.1 log length: 59,473 characters. The four new assertions are present as PASS lines: both mapped full-port interventions reject, diagnostics match, both complete snapshots remain unchanged, and neither revision advances. Final summary: **435 passed / 0 failed**. No actual GDScript parse/runtime error was found; the literal SCRIPT ERROR string occurs only in the workflow guard command. The malformed-JSON diagnostic is from the existing negative trace-store fixture.

The four new checks validate one corresponding capacity-rejection case, not every rejection path or general physical equivalence. No runtime feature was added. Current live HeldOutRoom still does not connect its drag/strike handlers to ParticipantEventProducer or SessionRecordingSession; actual participant-room recording and JSON export remain unimplemented. No human study was performed.


### Session 103 — verified current HEAD and integration gap (2026-12-23)

[Run #262](https://github.com/airanpaku-commits/main/actions/runs/51275802872) verifies starting HEAD `560f485902a889d757bc5d27b2d392ed7e8809cb`: job `158391248750`, all eight steps succeeded, decoded Godot 4.4.1 log 59,552 characters, **435 passed / 0 failed**. The malformed-JSON diagnostic in the log is emitted by the intentional corrupt-file fixture; corruption-handling assertions pass afterward. A Node.js 20 deprecation warning from `actions/checkout@v4` is non-fatal.

The live HeldOutRoom still does not wire its drag/strike/render lifecycle to the existing consented participant event producer and trace store. Those primitives already exist; the missing evidence is a scene-level trace proving that exported events match what the participant actually saw. Session 103 made no runtime changes. Next: a shared participant-safe projection used by both rendering and event production, followed by a consented scene-level JSON round-trip test with evaluator-only data excluded. Details: [Session 103](devlog/2026-12-23-session-103.md).


### Session 104 — Actions and integration audit (2026-12-23)

[Run #263](https://github.com/airanpaku-commits/main/actions/runs/51287226879) verifies parent SHA `28c80b456f67bf5c8d30b3f7c61251ec043a73d3`, not current documentation HEAD `7b9c9f7a3f0d9712377fc58b768b48c6103cf0a6`. Job `158429175640` completed with all eight steps successful; decoded 59,478-character Godot 4.4.1 log reports **435 passed / 0 failed**. The malformed-JSON diagnostic is emitted by the intentional corrupt-file fixture and is followed by passing corruption-handling assertions. Checkout emits a non-fatal Node.js 20 deprecation warning.

No runtime or test changes were made. The live HeldOutRoom remains disconnected from ParticipantEventProducer and consented SessionRecordingSession. Next: one participant-safe projection consumed by both drawing and event production, followed by consented scene-level drag/strike → displayed observation → explicit JSON export/parse tests. See [Session 104](devlog/2026-12-23-session-104.md).


## Session 105 — participant projection audit (2026-12-23)

Run #264 verifies `6a24c15` on Godot 4.4.1 with 435 passed / 0 failed; all eight job steps succeeded. It does not verify current HEAD `de6a7db`. Source inspection confirms `HeldOutRoom` still draws directly from its graph topology projection and does not start `SessionRecordingSession` or call `ParticipantEventProducer` from drag/strike. The expected `participant_projection.gd` does not exist. The producer, consent lifecycle and trace store exist but remain disconnected from the room. No runtime progress or local test run in this session. See [Session 105 devlog](devlog/2026-12-23-session-105.md).


## Participant-safe rendering projection (2026-12-23)

`ParticipantProjection.build()` creates a fresh allowlisted DTO from the held-out graph projection. The room renderer, drag preview and port hit-testing consume this DTO; the full graph projection remains available to the vibration adapter. Participant nodes contain neutral IDs, visible labels and positions; participant edges contain only endpoints and edge kind. Coupling, edge IDs, capacity, compatibility and arbitrary evaluator-only fields are not copied. Tests include an injected evaluator-only sentinel. This is an application boundary, not a security sandbox. The event producer and consented recording lifecycle are not yet wired to this projection; no live trace parity or human transfer claim is made.


## Session 107 — Session 106 CI verification (2026-12-23)

Run #266 verifies exact HEAD `9ab14c5a163fd1791d9b9fb5e67ed4638f5e1b6b` on Godot 4.4.1. Job `test` (ID `158542032550`) completed successfully; all eight steps succeeded: setup, checkout, Godot install, project import, main-scene smoke test, domain tests, checkout cleanup and job completion. The decoded 60,264-character log confirms **441 passed / 0 failed**. Six new participant-projection assertions passed, including eight-port coverage, revision agreement, field allowlisting and evaluator-sentinel stripping. The log contains an expected malformed-JSON parser error from a negative trace-discovery test; the test then passes and the workflow's script-error guard does not fail. Run: https://github.com/airanpaku-commits/main/actions/runs/51320454890.

This closes the verification gap recorded in Session 106. It does not verify later documentation commits or demonstrate human usability, discoverability, transfer or novelty. The next engineering step remains wiring consented participant event production to committed room actions and displayed qualitative observations; avoid recording pointer-motion streams by default.


## Session 109 — participant vocabulary boundary correction (2026-12-23)

### Question and hypothesis
Does the event producer accept only neutral object IDs that the current participant projection can actually emit? A mismatch here could allow trace events to reference objects that are not part of the participant-facing world, weakening trace validation and making later replay ambiguous.

### Verified facts
- Starting documentation HEAD at the previous checkpoint: `4bfed3611003abd20ea6c7041966207088dd3393`.
- `ParticipantProjection.ALLOWED_OBJECT_IDS` is exactly `object_01` through `object_05`.
- `ParticipantEventProducer.ALLOWED_OBJECT_IDS` previously allowed `object_01` through `object_08`.
- Existing producer test positively used `object_07`, so it encoded the broader vocabulary rather than the current held-out participant projection.
- `HeldOutRoom` uses the participant projection for visible nodes and hit testing. The event producer is still not connected to live room input.
- Repository-wide Actions enumeration is not exposed by the connected GitHub action set. Commit-scoped push/schedule lookup for the new test commit returned no run at first inspection; this is not evidence that CI passed or failed.
- All-state GitHub issue search returned zero open and zero closed issues. PR search returned zero open and zero closed PRs. There are no issue/PR targets to fetch comments/reviews for. Repository metadata did not expose a Discussions-enabled flag.

### Decision and rationale
Align the producer allowlist to the projection's current neutral ID vocabulary (01–05), rather than broadening the projection to IDs that do not exist in this held-out room. This is the narrowest correction and avoids accepting impossible participant references. Future generated worlds must introduce an explicit versioned vocabulary contract instead of silently widening either list.

### Exact changes
- Updated `scripts/participant_event_producer.gd`: removed `object_06` through `object_08` from `ALLOWED_OBJECT_IDS`.
- Updated `tests/test_runner.gd`: changed the valid producer fixture from `object_07` to the existing participant object `object_04`; added three negative assertions proving IDs 06, 07 and 08 are rejected.
- Runtime commit: `306c4ad7be8572b7d25d90f8899bdf3d1b0b42c6`.
- Test commit: `506fe5c59c3c7dd29ffb3d2c253aa62f8f9c3bad`.

### Test/CI results
- No local Godot execution was available in this session.
- No CI result is yet verified for `506fe5c`. Do not count the three new assertions as passing until the job steps and decoded Godot log are inspected.
- Prior baseline remains Run #266 on SHA `9ab14c5`: 441 passed / 0 failed; it does not cover these changes.

### Alternatives considered
- Expand ParticipantProjection to 01–08: rejected because those objects are not present in the current room fixture and visible topology.
- Keep the mismatch and rely on current call sites: rejected because the producer's contract should enforce the actual participant vocabulary.
- Replace fixed allowlists with a dynamic registry immediately: deferred; that requires a versioned, validated schema and is not needed for this fixed held-out room.

### Limitations and unresolved questions
- The producer is still not called by HeldOutRoom's drag/release or strike handlers.
- Recording consent UI and separate export consent UI are still absent from the room.
- No trace/display parity E2E or human participant test has been run.
- The allowlist remains static; generated participant worlds need a versioned vocabulary contract.
- The latest repository-wide Actions run cannot be enumerated through the currently exposed connector actions. Commit-scoped lookup is available but may return empty when the workflow does not trigger for a given event/path.

### Next step
Build the smallest room-level integration that starts a session only after visible explicit consent, records committed action attempts/resolutions and the exact qualitative observations displayed, and exposes a separate explicit export action. Add room-level tests for denied consent, accepted/rejected/cancelled drag, strike/display parity, JSON reload, and evaluator-only sentinel exclusion. Trigger and verify CI on the exact runtime/test commit.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


### CI verification update (2026-12-23)

After the initial commit-scoped lookup, the push run became available. [Run #269](https://github.com/airanpaku-commits/main/actions/runs/51355466934) verifies exact test commit `506fe5c59c3c7dd29ffb3d2c253aa62f8f9c3bad` (which includes producer allowlist commit `306c4ad7be8572b7d25d90f8899bdf3d1b0b42c6`). Job `test` ID `158661733952` completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded Godot 4.4.1 log length: 60,605 characters. Final summary: **444 passed / 0 failed**. The three new negative assertions for `object_06`, `object_07` and `object_08` each appear as PASS in the log.

Log interpretation: the string `SCRIPT ERROR:` appears in the workflow command text itself, where grep is configured to detect such output; it is not emitted by Godot as a runtime diagnostic. The only actual Godot `ERROR` in the test output is the known malformed-JSON negative fixture in trace discovery. Subsequent discovery assertions pass; the test process exits successfully and the workflow job concludes success. A Node.js 20 deprecation warning for `actions/checkout@v4` appears during cleanup; it did not fail the job.

This closes the pending CI check for the vocabulary correction. The later documentation-only commits are not covered by this run. No local Godot run was performed.


## Session 110 — participant recording integration gate (2026-12-24)

The latest directly verified Actions run available from commit-scoped lookup is [Run #269](https://github.com/airanpaku-commits/main/actions/runs/51355466934), for exact test SHA `506fe5c59c3c7dd29ffb3d2c253aa62f8f9c3bad`. Job `158661733952` and all eight steps succeeded; the decoded Godot 4.4.1 log reports **444 passed / 0 failed**. The three new negative assertions reject producer object IDs 06–08. The intentional malformed-JSON fixture emits an ERROR line, but subsequent handling assertions pass. The checkout Node.js deprecation warning is non-fatal. Current documentation HEAD `db8a542` has no matching commit-scoped push run; repository-wide latest-run enumeration is not exposed by the connected action surface.

A fresh source audit confirms the live `HeldOutRoom` uses `ParticipantProjection` for rendering/hit testing but still does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`. Live drag/release and strike are therefore not recorded, and the room has no explicit recording-consent or separate export-consent UI. Existing lifecycle, recorder, producer and trace-store/export primitives already exist and have unit tests; the remaining work is a consent-gated scene integration. No runtime/test code changed in Session 110 and no local Godot run was performed. See [Session 110 devlog](../devlog/2026-12-24-session-110.md).

External novelty check found adjacent overlap in [seeton/ai-world-rule-engine](https://github.com/seeton/ai-world-rule-engine): its public wiki describes declarative rule packages, a playable Godot world and GM/inspector flow, plus a Codex proposal bridge. This means generic AI-assisted mutable rule generation is not a defensible novelty claim. The remaining differentiator to test is participant-led blind causal discovery and transfer to a materially different held-out topology; no human evidence currently supports that claim. See [project wiki](https://github-wiki-see.page/m/seeton/ai-world-rule-engine/wiki) and [PoC track summary](https://github-wiki-see.page/m/seeton/ai-world-rule-engine/wiki/PoC-Tracks).

Next: visible consent before recorder creation; record committed drag attempts/resolutions and only the exact qualitative categories shown; require separate export consent; test denied consent, accepted/rejected/cancelled drag, strike/display parity, JSON reload and evaluator-only sentinel exclusion. No AI API, paid service, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## Session 111 — cancellation semantics (2026-12-24)

ParticipantEventProducer now accepts a distinct `cancelled` action-resolution category. This avoids misclassifying an explicit Escape/outside-release cancellation as `invalid_target`. Two new assertions cover the attempt/resolution pair and retained category. Runtime commit `3733247`; test commit `451187a`. Run #274 was queued for the exact test SHA when recorded; no result is claimed pending job-step and decoded-log inspection. Existing consent and export APIs already have unit coverage; the remaining gap is visible consent UI and live HeldOutRoom → producer → recorder wiring. See [Session 111](../../devlog/2026-12-24-session-111.md).


### Session 111 CI verification

[Run #274](https://github.com/airanpaku-commits/main/actions/runs/51381600340) tests exact SHA `451187a4b487fbf34734d5647a508ed121240343`. All eight steps succeeded; decoded Godot 4.4.1 log reports **446 passed / 0 failed**. The two cancellation-specific assertions both PASS. The malformed-JSON diagnostic is the expected negative fixture, not a failing test. Later documentation commits are not covered. See [Session 111](../../devlog/2026-12-24-session-111.md).


## Session 112 — consent integration audit (2026-12-24)

Session 112 performed a source/CI audit and made no runtime change. HeldOutRoom currently uses direct Node2D drawing and handles mouse drag, Escape/outside cancellation and Space strike, but does not instantiate SessionRecordingSession or ParticipantEventProducer. Existing lifecycle/producer/trace-store primitives already enforce consent and separate export consent and have unit coverage. The missing work is a complete scene integration: visible opt-in/decline before recorder creation; attempt plus accepted/rejected/cancelled resolution capture on every terminal path; recording only qualitative categories actually displayed; and a separate export-consent action. A disconnected consent widget or automatic recording was rejected as insufficient. No tests were run in this session. The last verified code test remains Run #274 for exact SHA 451187a: all eight steps succeeded and decoded Godot 4.4.1 log reports 446 passed / 0 failed. The intentional malformed-JSON fixture emits its expected parser diagnostic; checkout Node.js warning is non-fatal. Run: https://github.com/airanpaku-commits/main/actions/runs/51381600340. See [Session 112 devlog](../devlog/2026-12-24-session-112.md) (root README path: devlog/2026-12-24-session-112.md).


## Session 113 — recording integration contract (2026-12-24)

A fresh source audit found that the scene integration must preserve several existing recorder invariants: explicit consent before recorder creation; required session-start metadata (`build`, initial participant-world revision and a participant-safe topology fingerprint); exact attempt event sequence references for resolutions; one monotonic elapsed-time source; and observation events derived only from the qualitative categories actually rendered. The current strike method returns raw model output, so that raw dictionary must not cross the participant recording boundary. The producer already accepts `cancelled`, but HeldOutRoom still does not emit it.

No runtime/test code changed. Run #274 was re-fetched: all eight steps succeeded and the decoded Godot 4.4.1 log reports **446 passed / 0 failed** for exact SHA `451187a4b487fbf34734d5647a508ed121240343`. This does not verify the current documentation HEAD. See [Session 113 devlog](../../devlog/2026-12-24-session-113.md) for schema details, alternatives and unresolved fingerprint design.



## Session 114 — live integration boundary re-audit (2026-12-24)

### Question
Can the consent-gated recorder be connected to the current HeldOutRoom event handlers without losing terminal outcomes, leaking evaluator data, or misrepresenting CI?

### Verified repository and CI state
- Default branch main; repository is public, not archived, and connected permissions include push/admin.
- Latest commit search result: 4efa861b23bd69421a9fd4a3d5fe99d5f7679084 (Session 113 documentation). Commit-scoped push lookup for this exact HEAD returned zero workflow runs. This is neither a CI failure nor a success.
- Re-fetched Run #274 (ID 51381600340) for exact runtime/test SHA 451187a4b487fbf34734d5647a508ed121240343. Job test ID 158752518837 completed success. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length 60,790 characters; final summary 446 passed / 0 failed on Godot 4.4.1.
- The log explicitly shows PASS for consent denial, producer allowlist, accepted resolution, qualitative observation, cancelled resolution and no-consent capture rejection. The Parse JSON failed diagnostic is emitted by the deliberate malformed-JSON trace-discovery fixture; following discovery assertions pass. Checkout emits a non-fatal Node.js 20 deprecation warning.
- Run #274 does not cover documentation HEAD 4efa861. Repository-wide latest-run enumeration is unavailable through the connected Actions functions; exact-HEAD commit-scoped lookup is available.

### Live source audit
- HeldOutRoom has no recording-session or producer fields and does not instantiate either recording class.
- A successful begin_hold is followed by release_on/reattach_on, Escape cancellation or outside-port cancellation. Current handlers do not emit participant events.
- CableInteractionController.release_on/reattach_on clear transient held state before returning the graph operation result. The room adapter must capture source identity and attempt sequence before calling release; it cannot recover these from the controller afterwards.
- Graph rejection details currently arrive as free-form error strings. Do not infer rejection categories from arbitrary text. A stable machine-readable rejection code should be returned by the topology API or a narrow adapter mapping must be exhaustively tested.
- strike() returns raw model observations and independently builds Japanese display lines. Recording should use one allowlisted object/category list that drives both display text and producer calls; raw model dictionaries must remain outside the recorder.
- ParticipantProjection contains neutral IDs, port IDs, labels, Vector2 positions, edge endpoints/kinds and revision. Canonicalize these into sorted arrays before hashing; relying on dictionary iteration order or serializing the full graph is rejected.
- SessionRecordingSession, ParticipantEventProducer and SessionTraceStore already implement tested primitives. The missing part is room lifecycle/UI and an end-to-end path.

### Decision and alternatives
No runtime change was made in this audit. A full consent UI plus event wiring in one large edit would combine UI state, controller state, topology failure classification, timing and privacy boundaries without a scene-level baseline. A disconnected consent panel would also be misleading. Next implementation should first introduce a small room-owned recording adapter with deterministic projection fingerprinting, one monotonic session clock, pending attempt sequence/source identity, stable resolution categories, and one shared qualitative observation projection. Then add visible explicit opt-in/decline and a separate export action around that adapter.

### Exact changes and test results
- Re-fetched repository metadata, latest commit list, exact-HEAD workflow lookup, Run #274 jobs, steps and decoded log.
- Re-read HeldOutRoom, CableInteractionController, ParticipantProjection, ParticipantEventProducer, SessionRecordingSession, SessionEventRecorder, SessionTraceStore, test runner and technical design.
- No runtime or test code changed; no new test run. 446/0 is the verified Run #274 result for SHA 451187a only, not current HEAD.
- Updated this devlog, root README, prototype README and technical design with this audit and next implementation contract.

### External feedback scan
Compared against checkpoint 2026-12-23T14:28:00Z. All-state repository issue searches: open issues 0, closed issues 0, open PRs 0, closed PRs 0. No targets exist for conversation comments, reviews or inline review comments; no new external stable IDs/timestamps observed. Repository metadata does not expose a Discussions-enabled field, so Discussions state/access is unverified. No replies or reactions were made.

### Public engine facts checked
On 2026-12-24, official Godot documentation lists 4.8 stable (released 2026-12-10) and 4.7 as supported, 4.6 as partial, and 4.5/4.4 as end-of-life. The policy recommends the newest stable Godot 4 for new projects and testing migration regressions. CI remains pinned to 4.4.1; migration is a separate task and was not attempted.
- https://godotengine.org/download/archive/
- https://docs.godotengine.org/en/stable/about/release_policy.html

### Limitations and unresolved questions
- No live recording consent UI or export-consent UI in HeldOutRoom.
- No live drag/strike events; cancellation vocabulary is supported only at producer level.
- Graph failure categories are not yet a stable typed contract.
- Fingerprint canonicalization/versioning remains to be implemented.
- No human pilot; discoverability, causal understanding, transfer, novelty and enjoyment remain untested.
- Current engine CI uses an unsupported Godot branch; migration validation is outstanding.

### Next step
Implement the room-owned adapter and deterministic participant-projection fingerprint with tests first. Then connect successful begin/release/cancel terminal paths to attempt/resolution events, route display categories and observation events through one shared allowlisted projection, add visible opt-in/decline and separate export consent, and test full scene → trace → JSON reload → evaluator-sentinel exclusion. Inspect exact commit-scoped Actions and decoded logs before reporting counts.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## Session 115 — CI and live recording boundary checkpoint (2026-12-24)
Current documentation HEAD `c3c908c` has no matching push workflow run. Run #274 for exact code/test SHA `451187a4b487fbf34734d5647a508ed121240343` was re-fetched: all eight steps succeeded; decoded Godot 4.4.1 log reports **446 passed / 0 failed**. This is not a verification of current documentation HEAD. The live room still does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`; drag/strike events are not captured. Session 115 made no runtime/test changes. The next increment is a deterministic participant-projection-only fingerprint and room-owned adapter, followed by actual opt-in and separate export-consent controls. See [Session 115 devlog](../../devlog/2026-12-24-session-115.md).


## Participant projection fingerprint (2026-12-24)

`ParticipantProjectionFingerprint.build()` creates a versioned SHA-256 digest from the participant-facing projection only. It canonicalizes nodes by sorted neutral vertex key and edges by sorted canonical tuple; includes visible labels/positions and projection revision; and ignores outer evaluator-only fields. It does not accept the evaluator graph or raw fixture as input. This is intended as a stable session-start topology identifier, not a privacy guarantee or proof of causal equivalence. Tests were added for deterministic ordering, revision sensitivity and invalid input. Runtime/test commits: `d21af9d`, `7e8291e`. Exact-SHA CI is pending; no pass count is claimed.


### CI result — verified 2026-12-24

Run [#282](https://github.com/airanpaku-commits/main/actions/runs/51431001770) verifies exact test SHA `7e8291eb126852996de275bc66a087467866f8d5`. Job `test` ID `158923633126` completed successfully; all eight steps succeeded (setup, checkout, Godot install, import verification, main-scene smoke test, domain tests, checkout cleanup, completion). Decoded log length: 61,376 characters; Godot 4.4.1 summary: **450 passed / 0 failed**. All four fingerprint assertions are explicit PASS lines. The `SCRIPT ERROR:` text occurs in the workflow's grep command, not as a Godot diagnostic. The known malformed-JSON trace-discovery fixture emits its expected parser diagnostic; subsequent discovery assertions pass. Checkout Node.js 20 deprecation warning is non-fatal. This run verifies the exact runtime/test SHA, not later documentation-only commits.


## Undirected fingerprint edge canonicalization (2026-12-24)

Fingerprint v1 now sorts the two neutral endpoints within each undirected edge before sorting the edge list. A regression assertion covers reversed endpoint order. Runtime/test commits: `65257fd`, `7134c78`. Exact-SHA CI is pending; no new pass count is claimed. See [Session 117 devlog](../../devlog/2026-12-24-session-117.md).


### Session 117 CI — verified

Run [#286](https://github.com/airanpaku-commits/main/actions/runs/51441544734) verifies exact runtime/test SHA `7134c787773aa23ef28e589e38458be685adaaeb`: all 8 job steps succeeded; decoded log 61,475 characters; endpoint-reversal assertion explicitly PASS; **451 passed / 0 failed**. Documentation-only commits after this SHA are not covered. See [Session 117 devlog](../../devlog/2026-12-24-session-117.md).


## Session 119 — live recording integration and novelty re-audit (2026-12-24)

### Question
What is the actual remaining gap between the existing consent/recording primitives and a player-operable, consent-gated HeldOutRoom, and how should the experience claim be narrowed against current research?

### Repository and exact CI evidence
- Verified default branch `main` HEAD at session start: `238530904fd1cc9eaa8fa0f36b1a55df43b51176` (Session 118 checkpoint).
- Repository-wide Actions endpoint returned 288 total runs; newest enumerated run was #288, ID `51441688923`, push event, created 2026-12-23T21:25:14Z, head SHA `fc9925c0bcaad41679c1a9c259737c8c916493eb`.
- Job `test` ID `158960377251` completed success. All eight reported steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded job log length 61,475 characters. It explicitly reports `TEST SUMMARY: 451 passed, 0 failed`. Godot 4.4.1. The log explicitly passes consent-denial/no-recorder, no-consent event/phase rejection, accepted session start, accepted producer action/resolution/observation, cancellation semantics and producer refusal without consent. Checkout Node.js 20 deprecation warning is non-fatal.
- Run #288 checks out `fc9925c`, a documentation-only commit after runtime/test SHA `7134c78`. Its diff changes only the prototype README; the runtime/test tree is unchanged. Current main HEAD `2385309` is later documentation-only and has no matching push run. Therefore 451/0 is verified for the tested code tree, not a new test of the latest documentation commit.
- Exact push lookup for current HEAD returned no workflow run. No CI failure was found; do not label missing run as failure or success.

### Source audit — verified current main files
- `held_out_room.gd` still has no `SessionRecordingSession` or `ParticipantEventProducer` field/instance. It builds the participant projection and vibration adapter, directly handles mouse press/motion/release, Escape cancellation and Space strike.
- `cable_interaction_controller.gd` clears held source identity inside `release_on` / `reattach_on` before returning the graph result. A room adapter must snapshot source object/port before calling it.
- `participant_event_producer.gd` already supports neutral attempt IDs, action resolutions, allowlisted qualitative observation categories and `cancelled` outcomes. Its comment explicitly states it is an application boundary, not a sandbox.
- `session_recording_session.gd` already requires explicit recording consent before recorder construction and gates later event/phase writes.
- `session_trace_store.gd` separately requires explicit consent for save, export and deletion. The trace primitives are not the missing component.
- `test_runner.gd` already tests recorder lifecycle, producer allowlist, consent denial, trace persistence/reload and held-out room playability/topology. However, the room test does not assert any live events because the room is not wired to the recorder. The existing unit tests therefore do not establish end-to-end room capture.
- Strike rendering derives qualitative Japanese lines from raw model observations, but the room does not yet pass those same visible categories to the producer. A future integration must build one allowlisted visible-observation list and use it for both rendering and event capture; raw evaluator/model dictionaries must never be serialized.
- No runtime or test code changed in this session. No local Godot execution was available through the connected GitHub functions.

### External research and novelty adjustment
A fresh public search on 2026-12-24 found relevant adjacent work:
- `CausalGame` (PMLR 306, ICML 2026) evaluates LLM agents' causal reasoning through interactive games with hidden confounders, selection bias and noisy measurements. It is an agent benchmark, not evidence of the same human-facing experience. https://proceedings.mlr.press/v306/chen26l.html
- `From Gameplay Traces to Game Mechanics: Causal Induction with Large Language Models` (arXiv:2602.00190, 2026) infers VGDL mechanics from gameplay traces, including a structural-causal-model approach. https://arxiv.org/abs/2602.00190
- `Playing ZendoWorld` studies active visual concept induction through proposing experiments and receiving feedback. https://ml-research.github.io/ZendoWorld/
- `Multiverse Mechanica` (ICLR 2025) is a playable testbed for learning game mechanics through causal counterfactual worlds. https://openreview.net/forum?id=d9b7c8ebcf5977d2594f046f8290013a319c9ef5
- `Game of Hidden Rules (GOHR)` is another configurable hidden-rule trial-and-error benchmark. https://www.researchgate.net/publication/362172177_The_Game_of_Hidden_Rules_A_New_Kind_of_Benchmark_Challenge_for_Machine_Learning
- Previously identified `seeton/ai-world-rule-engine` remains adjacent on AI-assisted mutable rule packages and deterministic validation: https://github.com/seeton/ai-world-rule-engine

Decision: do not claim novelty for causal rule discovery, hidden-rule games, counterfactual mechanics, or AI-generated rules in isolation. The defensible hypothesis is narrower and still unproven: a human player discovers causal structure through embodied topology interventions, then transfers a compact causal model to a materially different held-out topology without being told the hidden rule. This is a proposed experience distinction, not a demonstrated first or a validated novelty claim. Human pilot evidence and a deeper comparison of participant-facing games remain required.

### Alternatives and rationale
- Add more isolated recorder tests: rejected as the next priority because the log already verifies the component-level consent and producer contracts; the missing risk is composition at the room boundary.
- Wire every callback directly to the producer: rejected because it duplicates event construction and risks losing the source identity/attempt sequence across controller state clearing.
- Build a room-owned adapter that snapshots source identity, assigns attempt sequence, classifies terminal outcomes, owns a monotonic session-relative clock, and exposes only the visible observation DTO: preferred. Keep UI consent and export consent distinct.
- Record raw strike output for later analysis: rejected because it would exceed the information actually shown to participants and risk evaluator leakage.

### Exact changes and tests
- No runtime/test changes; source audit only.
- Updated Session 119 devlog, root README, prototype README and technical design with exact run/job/log evidence, current source findings, negative result (no room integration), novelty literature and narrowed hypothesis.
- No new test count is claimed. Latest verified code-tree CI remains Run #288: 451 passed / 0 failed.

### External feedback scan
Since the previous checkpoint, repository-wide issue search returned 0 issues (open/closed) and PR search returned 0 PRs (open/closed). There are no issue/PR comment, review or inline-review targets, and no new external stable IDs/timestamps were observed. Discussions enabled/access remains unverified; repository metadata does not expose the flag and the connected fetch did not provide a usable Discussion listing. No replies or reactions.

### Limitations and unresolved questions
- No visible opt-in/decline UI in HeldOutRoom.
- No live drag attempt/resolution/cancellation capture.
- No shared display/event observation projection.
- No end-to-end scene → trace → JSON reload → evaluator-only sentinel exclusion test.
- Graph failure strings are not yet a typed rejection contract; mapping must be explicit and exhaustively tested rather than inferred from arbitrary text.
- No human pilot; discoverability, causal understanding, transfer, novelty and enjoyment remain untested.
- CI remains pinned to Godot 4.4.1; engine migration is separate.

### Next step
Implement a room-owned recording adapter with explicit dependencies and deterministic clock injection, then add scene-level tests that: (1) declined consent creates no recorder/events; (2) accepted drag records exactly one attempt and one accepted resolution; (3) rejected target and Escape/outside cancellation remain distinct; (4) strike rendering and observation events share the same allowlisted qualitative DTO; (5) recorder JSON reload preserves event order and sequences; (6) evaluator-only sentinel strings are absent from all participant payloads. Only after these pass, add visible opt-in/decline and separate export-consent controls to the actual room.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## Session 120 — latest Actions, source re-check and causal-game comparison (2026-12-24)

### Question and hypothesis
Does the latest repository state materially change the room-integration gap or the novelty boundary? Hypothesis: the remaining engineering risk is composition of already-tested consent/producer/store primitives with the actual pointer/strike lifecycle, while the research contribution must be evaluated as a human-facing embodied transfer experience rather than generic causal discovery.

### Repository and latest Actions evidence
- Re-read repository metadata: public repository, default branch `main`, owner `airanpaku-commits`; current main HEAD is `b3b27d8485a0cbf5bd46723792983f9cc9f66a20`, committed 2026-12-23T23:32:45Z.
- Queried repository Actions runs directly. GitHub returned `total_count=289`; newest enumerated run is #289, ID `51464381962`, push event, head SHA exactly `b3b27d8485a0cbf5bd46723792983f9cc9f66a20`, created 2026-12-23T23:32:49Z, conclusion success. Thus unlike the prior session's #288, #289 does test the then-current main HEAD.
- Job `test`, ID `159037516535`: all eight reported steps succeeded — Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded log length: 61,475 characters. It explicitly reports `TEST SUMMARY: 451 passed, 0 failed`; Godot 4.4.1. Relevant assertions explicitly pass: no recorder on denied consent; no event/phase capture without consent; accepted session start and events; neutral object allowlist; cancellation distinct from rejected target; export requires separate consent; export excludes evaluator-only fixture data; export does not mutate source recorder.
- Expected malformed-JSON negative fixture emits a Godot JSON parse diagnostic, followed by passing discovery assertions. Checkout Node.js 20 deprecation warning is non-fatal. No failed step or CI regression found.
- Latest commit is documentation-only. Its diff adds Session 119 records to root README, technical design, prototype README and devlog; no runtime/test files changed. Therefore 451/0 is current-main CI, but does not mean the missing HeldOutRoom integration exists.

### Source audit — current main tree
- Fetched recursive Git tree at exact HEAD and then fetched exact blobs for `held_out_room.gd`, `cable_interaction_controller.gd`, `participant_event_producer.gd`, `session_recording_session.gd`, `session_trace_store.gd`, `test_runner.gd`, and `held_out_room.tscn`.
- `HeldOutRoom._ready()` builds fixture, graph, controller and projections only. It does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`; there is no recording-consent UI. Pointer press/motion/release, Escape cancel and Space strike are directly handled by the room.
- `CableInteractionController.release_on()` snapshots its own source locally, clears held identity, then returns graph attach result. A room adapter must snapshot source object/port and attempt identity before calling it.
- `ParticipantEventProducer` accepts intents `reattach_cable` and `strike`, neutral object IDs 01–05, typed allowlisted rejection categories, and qualitative intensities none/low/medium/strong. It is documented as an application boundary, not a security sandbox.
- `SessionRecordingSession.start()` constructs the recorder only after explicit consent and gates writes while active. `SessionTraceStore` separately gates save/export/delete; the latest log verifies separate export consent and evaluator-secret exclusion.
- Existing unit tests exercise these components independently, but the room playability test only validates projection/topology and does not assert live captured attempts/resolutions/observations. Component tests must not be represented as end-to-end room capture.
- The room's current strike renderer converts model observations directly to Japanese display strings. No shared participant-safe DTO is passed to both display and producer. Raw model/evaluator dictionaries must remain excluded.

### External research re-check and decision
- Fresh search reconfirmed `CausalGame` as an ICML 2026 Oral paper in PMLR 306, pages 13726–13765, published 2026-07-06. It is an interactive benchmark for LLM agents acting as drone designers: active experiment design, noisy/censored observations, hidden confounders, 14 scenarios, exploration followed by one-shot held-out evaluation. The public benchmark README describes exploration with up to 10 deployments followed by evaluation on a 1,000-drone fleet. Sources: https://proceedings.mlr.press/v306/chen26l.html and https://github.com/CausalGame/CausalGame.
- This is materially closer than a generic hidden-rule toy: it already combines interactive causal discovery and held-out evaluation. The distinction still worth testing is not “causal discovery plus transfer” in the abstract, but a human-controlled, embodied manipulation of visible topology with an explicit transfer of the player's compact causal model to a structurally different held-out topology. Even this is a hypothesis, not a first claim; a broader participant-facing-game comparison remains necessary.
- Prior adjacent work remains relevant: ZendoWorld (active concept induction), Multiverse Mechanica (counterfactual game mechanics), GOHR (hidden rules), and seeton/ai-world-rule-engine (AI-assisted mutable rules). No new verified evidence was found that establishes our proposed human experience as novel.
- Decision: preserve the narrower human experience hypothesis; prioritize an actual player-operable prototype and pilot over more generic AI rule-generation machinery.

### Alternatives and rationale
- Continue isolated unit-test expansion: rejected for now; latest tests already establish recorder/consent/export component contracts, while the room-to-recorder seam remains untested.
- Directly write event payloads in every input branch: rejected; duplicates policy and risks sequence/source drift.
- Room-owned adapter: preferred. It should snapshot source identity before controller release, assign monotonic attempt sequence and injected monotonic elapsed time, translate graph outcomes through explicit typed categories, and emit only the same qualitative DTO used for display. Recording consent and export consent remain independent.
- Implement a broad refactor in this run: deferred. Although exact source is now available, the current connector provides GitHub read/write operations but no local Godot runtime. A multi-file GDScript/UI change without executable local feedback would create avoidable risk; CI can validate only after committing, but cannot be used as a substitute for careful construction and focused review.

### Exact changes and test results
- No runtime or test files changed. This is an honest no-runtime-progress session, not an implementation-complete claim.
- Added this Session 120 record and appended the verified Actions/source/research checkpoint to root README, prototype README and technical design.
- CI: exact current HEAD #289, job #159037516535, 8/8 steps succeeded, decoded log 61,475 chars, 451 passed / 0 failed. No new tests were added in this session.

### External feedback scan
- Repository-wide GitHub Issues endpoint returned an empty array for all states; Pull Requests endpoint returned an empty array for all states. Therefore there are no issue/PR conversation-comment, review-submission or inline-review targets to fetch; no new stable IDs/timestamps/authors/targets were observed. No reactions or replies were made.
- Discussions endpoint is not available through the approved GitHub fetch surface (request rejected as an unsupported endpoint); repository metadata does not expose `has_discussions`. Discussion enablement and comments remain unverified. No replies/reactions.

### Limitations and unresolved questions
- No visible recording opt-in/decline UI in HeldOutRoom.
- No live drag attempt/resolution/cancellation capture or shared display/observation DTO.
- No scene-level trace round-trip and evaluator-sentinel test.
- Graph outcome errors are still free-form strings; mapping must not use substring guessing. A typed rejection result at the graph/controller boundary is preferable.
- No human pilot; discoverability, causal understanding, transfer, novelty and enjoyment remain untested.
- CI remains pinned to Godot 4.4.1; engine migration is separate.

### Next step
Implement a small room-owned recording adapter and integrate it into HeldOutRoom. First introduce/verify a typed outcome mapping for attach/reattach failures; then snapshot source before release, create exactly one attempt and one resolution, and construct a single participant-safe observation DTO consumed by both draw text and producer. Add deterministic-clock room tests for declined/accepted consent, accepted/rejected/cancelled drags, strike/display parity, JSON reload/order and evaluator-only sentinel exclusion. Add visible opt-in/decline and separate export-consent UI only once the integrated path is tested.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## Session 122 — 2026-12-24

- Runtime change: introduced `ParticipantObservationPresentation` as a participant-safe qualitative DTO. It accepts only a participant object ID and one allowlisted intensity, returns the exact display text plus neutral observation ID/category, and deliberately drops amplitude, path, physical parameters and evaluator metadata.
- `HeldOutRoom.strike()` now uses this single conversion for visible observation lines instead of independently formatting raw model output. This is a display-boundary improvement; it does **not** yet record observations into a live session.
- Added seven assertions: valid mapping, exact Japanese display text, neutral ID/category, omission of amplitude/path/evaluator sentinel, malformed node rejection, evaluator-semantic ID rejection and unknown category rejection.
- Exact runtime/test SHA: `68e95b2d9c4c6474c9063caaa878683daea8113f`. Run #293 (ID `51491140677`), job `159127014858`: all 8 steps succeeded; decoded log length 62,628 chars; exact summary **458 passed / 0 failed**. Godot 4.4.1. Run URL: https://github.com/airanpaku-commits/main/actions/runs/51491140677.
- The log contains expected negative-fixture JSON parser diagnostics, including the malformed-node-ID test; the test runner still exits with 458/0. The workflow's `SCRIPT ERROR:` grep pattern is command text, not a Godot runtime diagnostic.
- Intermediate CI: helper-only SHA `a7e5375`, Run #291, also completed successfully with 451/0. The final test SHA is Run #293; no claims are made for the latest docs-only commits.
- Alternative rejected: pass raw vibration observations directly to the event producer. Decision: first normalize the exact player-facing qualitative result at one boundary, ensuring the UI cannot silently format one value while a recorder later stores another.
- Limitation: Room does not yet instantiate `SessionRecordingSession` or `ParticipantEventProducer`; no consent UI, drag attempt/resolution capture, persistence, separate export consent flow or room-level trace round-trip exists. This change is not the live integration milestone.
- Next: add deterministic typed outcomes at the graph/controller boundary, then integrate consent-gated Room recording and feed the same DTO to display and producer. Keep export under separate explicit consent. Follow with room-level tests for accepted/rejected/cancelled drags, strike/display parity, JSON reload and evaluator-sentinel exclusion.
- Current public engine fact: Godot 4.9 dev 1 was published 2026-12-23; it is a pre-release, not a stable migration target. Godot 4.8 remains the current stable release (2026-12-10). Official sources: https://godotengine.org/article/dev-snapshot-godot-4-9-dev-1/ and https://godotengine.org/download/archive/. CI stays on 4.4.1 pending a separate stable-version compatibility migration.
- Feedback since checkpoint: Issues all states 0; PRs all states 0. No issue/PR conversation comments, review submissions or inline threads were available; no new external author/ID/timestamp/target/URL. Repository metadata explicitly reports `has_discussions=false`; Discussions are disabled, so no Discussion comments can exist to inspect. No replies or reactions.
- No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## Session 124 — Cable resolution contract (2026-12-24)

`PortTopologyGraph` now emits a stable rejection category at the source of validation: `invalid_target` (default), `incompatible`, `capacity`, or `occupied`. `CableInteractionController` adds `resolution_outcome` (`accepted`, `rejected`, `cancelled`) and normalizes accepted/cancelled categories to `none`/`cancelled`. The graph remains authoritative; the controller does not parse human-readable errors.

Tests now cover accepted release, invalid target, incompatible release/reattachment, capacity rejection, duplicate physical attachment as occupied, explicit cancellation and unchanged topology after duplicate rejection. Two failed runs exposed a fixture issue: both the source and receiver endpoint needed capacity 2 to reach the duplicate check after capacity validation. The production check order was retained. Run #300 verifies SHA `477f1dd963d2330930d8be7ae8f91e43361e8df8`: 8/8 steps, Godot 4.4.1, decoded log 63,782 chars, **468 passed / 0 failed**. Earlier failed runs and diagnosis are retained in [Session 124](../../devlog/2026-12-24-session-124.md).

This is not yet a versioned persisted schema and is not live room recording. HeldOutRoom still needs visible recording consent, a room-owned session/producer, source/attempt snapshot before release, and JSON round-trip tests. Keep export consent separate. Human transfer/discovery outcomes remain untested.


### Session 124 main-branch verification

The code/test SHA `477f1dd963d2330930d8be7ae8f91e43361e8df8` was fast-forwarded to main. [Run #302](https://github.com/airanpaku-commits/main/actions/runs/51509071871) verifies that exact SHA on main: 8/8 steps, Godot 4.4.1, decoded log 63,549 chars, **468 passed / 0 failed**. Later docs HEAD `887b58a` is not covered. See [Session 124 devlog](../../devlog/2026-12-24-session-124.md).


Session 124 failure history correction: Run #301 on main for intermediate SHA `b6be29d` reproduced the single duplicate/occupied fixture failure (467/1; 63,717-char decoded log). The final `477f1dd` main SHA passed in Run #302 (468/0). See [Session 124](../../devlog/2026-12-24-session-124.md).


## Session 125 — Live recording integration audit (2026-12-24)

A fresh source audit confirms that HeldOutRoom still does not instantiate SessionRecordingSession or ParticipantEventProducer. Strike uses ParticipantObservationPresentation for display but does not record an observation. Drag begin/release/cancel is not recorded at room level. No visible room recording-consent UI or separate export-consent UI exists.

Run #302 verifies exact runtime/test SHA 477f1dd963d2330930d8be7ae8f91e43361e8df8: Godot 4.4.1, all 8 steps successful, decoded log 63,549 chars, **468 passed / 0 failed**. Its log includes consent/session and producer unit tests; these do not establish live Room integration. Current documentation HEAD 0bb890e has no matching push run.

No runtime changes or local tests were made. Retrieval using guessed paths for session/producer sources returned 404; exact source paths and APIs must be established before wiring. Next: inspect actual APIs, implement Room-owned recording consent and session lifecycle, capture drag attempt/resolution with one sequence, pass the exact displayed observation DTO to the producer, and keep export consent separate. Add room-level trace round-trip and evaluator-sentinel tests. Human transfer/discovery remains untested.


## Session 126 — Recording API contract audit (2026-12-24)

The exact session/producer paths and signatures have now been verified; this supersedes the Session 125 path-resolution limitation. `SessionRecordingSession.start()` gates recorder creation on explicit consent. `ParticipantEventProducer` records neutral action attempts/resolutions and qualitative observations; cancellation is `cancelled`. The recorder's session-start payload requires build, initial revision and topology fingerprint.

HeldOutRoom still does not instantiate the session or producer. Its drag handler and strike display remain unrecorded. The next runtime change must add an explicit consent interaction, retain source identity/attempt sequence across release, and use the same validated observation presentation for display and recording. Export consent must remain separate.

[Run #306](https://github.com/airanpaku-commits/main/actions/runs/51517573542) verifies code tree `477f1dd`: 8/8 steps, Godot 4.4.1, decoded log 63,543 chars, **468 passed / 0 failed**. Current documentation HEAD `b9d6c2d` is later and not independently tested. No runtime change or local test was made in Session 126.


## Session 127 — Consent-gated live Room recording (2026-12-24)

HeldOutRoom now presents an explicit Y/N recording choice before accepting gameplay input. Y starts SessionRecordingSession and ParticipantEventProducer using the participant projection revision and canonical fingerprint; N permits unrecorded play without creating a recorder. Drag release/cancel emits a paired attempt/resolution using the controller's typed outcome. Strike records only the neutral ID and qualitative intensity from the same ParticipantObservationPresentation DTO used for displayed text. The initial trace contains the participant projection fingerprint, not evaluator topology.

Room integration tests cover no decision, declined consent, affirmative consent, rejected drag, cancelled drag, strike observation capture, evaluator/raw-physics exclusion and JSON round-trip. They do not yet cover an accepted Room-level drag. Attempt and resolution are appended together at completion; pickup-time timestamping remains a follow-up. Trace remains in memory; no automatic save/export was added. TraceStore export still independently requires explicit consent.

Run #309, exact SHA 5fc862f0e657d53c66fa924a6462fcc3e5b6e8e9, job 159271904310: all 8 steps successful, Godot 4.4.1, decoded log 65,010 characters, 483 passed / 0 failed. No local Godot run was performed. Expected malformed-JSON negative fixtures emitted parser diagnostics. CI: https://github.com/airanpaku-commits/main/actions/runs/51535570616

Limitations: no accepted Room-level drag test yet; attempt elapsed time is completion-time rather than pickup-time; no Room persistence/export UI; no human pilot. Next: correct pickup timestamp, test accepted drag, then implement participant-visible export while preserving separate explicit export consent. Human causal understanding and transfer remain untested.


## Session 128 — 2026-12-24

Session 128 corrects drag-attempt timestamps to pickup time and adds accepted Room-level topology attachment coverage alongside rejected and cancelled paths. CI is pending for exact test SHA 0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9; the prior 483/0 Run #309 does not cover this change. See [Session 128](../../devlog/2026-12-24-session-128.md).


## Session 128 CI confirmation

[Run #312](https://github.com/airanpaku-commits/main/actions/runs/51545190933) verifies exact test SHA `0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9a`: Godot 4.4.1, 8/8 steps, decoded log 65,378 chars, **487 passed / 0 failed**. Accepted/rejected/cancelled Room drags and pickup-time timestamp assertion explicitly pass. Later documentation commits are not covered.


## Session 129 — 2026-12-24

The current verified runtime baseline is [Run #312](https://github.com/airanpaku-commits/main/actions/runs/51545190933): exact code/test SHA `0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9a`, Godot 4.4.1, 8/8 steps, **487 passed / 0 failed**. This verifies Room capture and TraceStore's separate export-consent/participant-only serialization API, not a destination picker or browser download.

No runtime changes in Session 129. Export UI is intentionally gated because `project.godot` does not declare desktop vs Web target; Godot FileDialog filesystem access is not available to sandboxed Web builds. See [Trace Vault UI contract](../../experiments/exp-001/trace-vault-ui-contract.md) and [Session 129 Devlog](../../devlog/2026-12-24-session-129.md).


## Session 130 — verified current baseline (2026-12-24)

The repository main HEAD `32d6c081059c4fecbebe20932a1b1b8cbb3fb2f4` is covered by [Run #315](https://github.com/airanpaku-commits/main/actions/runs/51555068219). The exact decoded Godot 4.4.1 job log reports **487 passed / 0 failed**; all eight workflow steps succeeded. The log explicitly covers the participant recording-consent gate, accepted action/resolution/observation capture, evaluator-semantic and disallowed-ID rejection, cancelled cable attempts, and refusal to capture without consent. Two malformed-JSON parser diagnostics are expected negative fixtures; the job summary remains 487/0. The actions/checkout@v4 Node.js 20 deprecation warning occurs during cleanup and did not fail the run.

This is an engineering baseline, not evidence of human discovery, transfer, comprehension or enjoyment. The Trace Vault destination adapter and participant-facing UI remain unimplemented. The deployment target is not declared in `project.godot`; do not assume desktop or Web. See [Session 130 devlog](../../devlog/2026-12-24-session-130.md).



## Session 136 — Schema-v4 contract refinement (2026-12-25)

Schema v4 must persist a protocol profile at session start; keep the v3 allowlist unchanged. Apply the one-shot model_committed requirement only to the A-to-B profile, and enforce the same rule during replay. Generic sessions retain existing transition behavior. The coordinator, not just the recorder, must block B mutation/strike until forecast completion. Run #316 verifies exact code SHA b8042ae162ec4a2faf32698c42a8c5e34c43a7db at 487/0; it does not cover current documentation HEAD. No runtime/tests changed. See [Session 136](../../devlog/2026-12-25-session-136.md).


## Session 137 — Schema-v4 migration replay trap (2026-12-25)

### Question and hypothesis
Can schema v4 be introduced by changing SCHEMA_VERSION and adding protocol_profile/model_committed while retaining the current replay path? Hypothesis: no; legacy migration must normalize version-specific payloads before replay through the v4 validator.

### Verified source facts
- Current main at start: 645f955f6c76980d8f7954ffa6ce10c7d7efa052 (confirmed by repository-scoped commit search ordered by committer date).
- In `session_event_recorder.gd`, SCHEMA_VERSION is 3; EVENT_PAYLOAD_KEYS is closed; `session_started` requires only build, initial_world_revision and topology_fingerprint.
- `load_json` accepts serialized versions 1, 2 and 3, then creates a candidate recorder and replays each normalized event through `candidate.append_event`. Appended events receive the candidate's current SCHEMA_VERSION.
- `session_recording_session.gd` has `start(recording_consent, session_id, phase, start_payload)`; it creates the recorder only after explicit consent and currently has no protocol-profile argument.
- `project.godot` does not pin an engine version or identify a desktop/Web deployment target.

### Newly identified migration trap
When SCHEMA_VERSION becomes 4 and v4 `session_started` requires `protocol_profile`, unchanged replay of v1-v3 events through the v4 append validator will reject legacy `session_started` payloads. A safe migration adapter must normalize legacy start payloads to an explicit generic profile before candidate replay. It must not fabricate `model_committed`, hidden evaluator data, or participant statements. Preserve the original serialized version for validation decisions until each legacy event has passed its version-specific normalization; then emit normalized in-memory events as v4. This is a migration rule, not permission to loosen the v3 allowlist.

A second compatibility requirement: v1/v2 forecast payload normalization already occurs before append. Keep that transformation version-scoped and test it alongside the new generic-profile normalization. Migration must be atomic: on any invalid event, the target recorder remains empty and unchanged.

### Decision and alternatives
- Selected: explicit migration adapter (v1/v2 forecast conversion plus legacy generic-profile injection) followed by strict v4 candidate replay.
- Rejected: adding an optional protocol_profile to v3; this changes a closed schema contract.
- Rejected: fabricating a commitment for legacy traces; it would falsely attribute an unrecorded cognitive act to a participant.
- Rejected: replaying all legacy payloads with permissive v4 validation; it would erase version-specific guarantees.

### CI and source verification
- Current main HEAD at start: 645f955f6c76980d8f7954ffa6ce10c7d7efa052. Push-triggered workflow lookup for this exact SHA returned no runs.
- Rechecked Run #316 (ID 51564966518), job 159369159382. All eight job steps completed successfully: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Re-fetched decoded job log: 65,297 characters; final line reports `TEST SUMMARY: 487 passed, 0 failed`. Explicit tail assertions include producer rejection of object_06/07/08, rejection of unrecognized observation content, no append on rejected inputs, cancellation distinction, and refusal to capture without consent. The cleanup log includes an actions/checkout@v4 Node.js 20 deprecation warning; it did not change job conclusion.
- Run #316 tests exact code SHA b8042ae162ec4a2faf32698c42a8c5e34c43a7db, not current main HEAD 645f955. No current-HEAD CI or local Godot test is claimed.
- Attempts to locate test/workflow files using likely paths returned 404; repository code-search queries returned no matches. No source/runtime/test files were changed because the exact test runner path and executable local engine were not established in this run. This is recorded as a deliberate no-code-progress result, not a successful implementation.

### Current public engine facts
Godot 4.8 stable was released 2026-12-10; 4.9-dev1 is dated 2026-12-23 and is development-only. The official release policy recommends the newest stable version for new projects and testing regressions when moving minor versions. Keep CI on 4.4.1 until a separately controlled 4.8 compatibility run is possible; do not move to 4.9-dev1. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.

### Feedback scan
Open and closed issue searches each returned zero; open and closed PR searches each returned zero. Consequently no issue conversation comments, PR conversation comments, review submissions, or inline review threads had targets; no new external IDs/authors/timestamps/URLs were observed. Repository metadata does not expose `has_discussions`; Discussions availability and comments remain unverified. No replies or reactions were made.

### Limitations and unresolved questions
- The actual test runner path and CI workflow path were not found through the current search surface; guessed paths returned 404.
- No v4 code, local test, current-HEAD CI, A-to-B Coordinator test, or human pilot was completed.
- Need decide exact generic profile identifier and whether participant model text should be free-form or bounded structured fields before implementation.
- Need test that failed migration leaves the target recorder entirely unchanged, including phase, event array, elapsed clock and all derived indexes.
- Need verify current branch head again before writes; commit-scoped workflow lookup is not repository-wide latest-run enumeration.

### Next step
Locate the actual test runner and CI workflow through repository tree/code search or commit diffs. Implement the migration adapter and v4 profile/event contract in isolation; add fixtures for v1, v2 and v3 imports, v4 round-trip, generic-profile behavior, missing/duplicate/late commitment, bounded payload validation, and atomic failure. Then run local Godot if available and verify the exact pushed SHA through Actions job steps and decoded logs. No paid AI API, external cost, public post/issue/PR/Discussion, reply or reaction was used.


## Session 138 — Implementation path recovery (2026-12-25)

The source and test runner paths are now verified. Recorder: `scripts/session_event_recorder.gd`; lifecycle: `scripts/session_recording_session.gd`; runner: `tests/test_runner.gd`. The recorder integrity suite begins at line 1422. The current runner explicitly expects legacy v1 exports as schema 3, so a v4 migration must update the expectation and add explicit v3-import coverage. Run #316 verifies only code SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`: 8/8 steps, Godot 4.4.1, decoded 65,297-character log, 487 passed / 0 failed. Current main HEAD `79352f3` is not covered. No runtime/tests changed in this session; no local Godot execution is claimed. Next: implement profile-aware v4 recorder/lifecycle changes and versioned migration fixtures as one focused change, then verify the exact CI SHA and decoded log.


## Session 139 — Corrected live-recording audit (2026-12-25)

A fresh GitHub API audit supersedes the stale checkpoint that said HeldOutRoom did not integrate recording. Current main already contains a consent-gated live integration in `scripts/held_out_room.gd` and room-level tests in `tests/test_runner.gd`.

Verified behavior:
- The room starts without a recording session or producer. Before an explicit decision, gameplay input is gated; Y grants recording consent and N declines recording.
- A granted session creates the recorder and participant event producer only after the consent decision.
- Drag pickup time is captured; release records the controller's accepted/rejected/cancelled resolution. Strike records only the neutral participant ID and qualitative intensity emitted by the participant observation presentation DTO.
- The room test checks one attempt/resolution for rejected, accepted and cancelled drags, pickup-time timestamping, visible observation category, evaluator/raw-physics sentinel exclusion and JSON round-trip.
- Existing lifecycle and trace-store tests verify denied consent, no capture without consent, separate explicit export consent, portable export, and no evaluator-only fixture data in exported events.

Latest Actions enumeration (repository-wide API, first page, 10 runs; total_count 319): Run #319, ID 51652566344, push event, exact tested SHA 1e4a91c79ee29946ed5cb0266148b22f7c56c4e0, job 159661939573. All eight reported job steps succeeded. Decoded log length 65,369 characters; final line: `TEST SUMMARY: 487 passed, 0 failed`. The expected malformed-JSON negative-fixture diagnostics occur before their corresponding PASS assertions. URL: https://github.com/airanpaku-commits/main/actions/runs/51652566344. Current main HEAD is da812e4f1a36d6f098e3482a7819ed6a7557290b; Run #319 tests its parent code commit, not the documentation-only HEAD.

Correction to priority: minimal consent-gated HeldOutRoom recording is no longer future work; it is present and covered by Run #319. The next implementation priority is schema v4 profile-aware recording and v1-v3 migration. Current recorder is still schema v3. Do not duplicate the existing room integration.

Public comparison refresh: seeton/ai-world-rule-engine describes a Godot 4 data-driven rule-package simulation and AI-proposed rule workflow (https://github.com/seeton/ai-world-rule-engine; issues https://github.com/seeton/ai-world-rule-engine/issues/60 and /issues/85). This confirms that AI-assisted rule generation/editing is not a sufficient novelty claim. The potentially differentiating claim remains blind causal discovery and transfer to a held-out topology, which has not been evaluated with human participants.

Feedback/access: repository API reports issues=[] and pulls=[] (all-state REST lists); has_discussions=false. Thus no issue/PR conversation comments, reviews or inline review comments have targets; Discussions are disabled according to repository metadata. No replies or reactions were made.

No runtime code changed in this session. No local Godot run was performed. Human discovery, causal understanding, transfer, novelty and enjoyment remain untested.


### Session 140 — v4 commitment contract

Schema-v4 design is now fixed: required profiles `generic_v1` and `a_to_b_transfer_v1`; A-to-B requires one immutable `model_committed` event in `unprompted_exploration` before transition to `forecast_trial`. Required trimmed fields are `causal_claim`, `alternative_hypothesis`, and `counterfactual`, each 1–1,000 characters. Generic sessions preserve current behavior. v1-v3 imports normalize to `generic_v1` without synthesizing participant commitments; v3's closed allowlist remains unchanged. Recorder replay must enforce the same rules, and failed migration must be atomic. This is a design decision only; runtime code and tests are unchanged. See [Session 140](devlog/2026-12-25-session-140.md) and [technical design](experiments/exp-001/technical-design.md).


## Session 141 — Schema v4 recorder implementation

The recorder now writes schema v4 with explicit `generic_v1` or `a_to_b_transfer_v1` profile. A-to-B sessions require exactly one `model_committed` event during `unprompted_exploration` before entering `forecast_trial`. The event stores trimmed `causal_claim`, `alternative_hypothesis`, and `counterfactual` fields, each bounded to 1–1,000 characters. Generic sessions retain their previous phase behavior.

v1/v2/v3 imports are normalized to generic v1 and do not synthesize commitments. The lifecycle API now accepts an optional profile. Tests were added for profile behavior, commitment validation, JSON replay, missing-commitment replay rejection and v3 migration.

Code/test commits:
- `9b092780b7f7c20fa8a0eebec7200389904f985d`
- `0767805b67b1f3dac79b6ece63086e03f5a18b0e`
- `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`

Run #324 (https://github.com/airanpaku-commits/main/actions/runs/51677933686) was created for exact test SHA `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`; it was queued at the last inspection. No v4 pass count is claimed until job steps and decoded logs are inspected. No local Godot run was performed.

Next: verify CI, then add adversarial profile-envelope mismatch, unknown-profile, failed-load full-state atomicity, v2/v3 migration round-trip and lifecycle/coordinator profile tests. Human discovery and transfer remain untested.


### Session 141 follow-up — replay hardening and literature scan

#### Additional runtime changes
- `788d0e3922d9270a54df7ee2df5367f06efe3b8d`: reject A-to-B sessions initialized directly in `forecast_trial`; the profile cannot bypass exploration by choosing a later constructor phase.
- `37fb49a5f4e0d5f73cce68ddff38cbac165dae50`: test the A-to-B lifecycle profile, skipped initial phase, envelope/start-event profile mismatch, missing start-event profile, and unchanged destination profile/clock/indexes after failed replay.

#### CI state
- Run #324 (ID `51677933686`) completed successfully for exact SHA `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`. Job `159745992899`; all eight job steps succeeded; decoded log length 66,678 characters; final result `503 passed, 0 failed`. The v4 generic profile, A-to-B commitment gate, duplicate rejection, v4 replay and v3 generic migration assertions explicitly passed. URL https://github.com/airanpaku-commits/main/actions/runs/51677933686. This run does not include the subsequent hardening commits.
- Run #325 (ID `51678008206`) is a documentation-triggered run for `81760d0bf3d873c8575996d8928c181d7436bad0`; it was in progress at the last check.
- Run #326 (ID `51678077937`) was queued for hardening code SHA `788d0e3922d9270a54df7ee2df5367f06efe3b8d`. No result is claimed yet for the latest code/test changes.
- Previous expected malformed-JSON negative fixture diagnostics appear in #324, followed by PASS assertions. The grep expression for SCRIPT ERROR is visible in shell command text, not an emitted Godot script error. Checkout emits a Node.js 20 deprecation warning during cleanup.

#### Public research update (searched 2026-12-25)
- Xiang et al., *Grounding Before Generalizing: How AI Differs from Humans in Causal Transfer* (arXiv:2604.24062, 2026-04-27): reports that human learners transfer causal structures after minimal exposure in the OpenLock paradigm, while RL agents require environment-specific grounding; model performance differs across text and visual conditions. This is adjacent evidence for measuring human-vs-agent transfer, not proof that this prototype is novel. https://arxiv.org/abs/2604.24062
- Chen et al., *CausalGame: Benchmarking Causal Thinking of LLM Agents in Games* (ICML 2026 / PMLR 306): evaluates LLM agents in 14 interactive causal-discovery game settings with hidden confounders, selection bias and noisy measurements. It benchmarks agent reasoning, not the player's subjective discovery experience. https://proceedings.mlr.press/v306/chen26l.html
- Lee et al., *Controlling human causal inference through in silico task design* (Cell Reports, 2024-02-27): reports a task-control framework evaluated with 126 human subjects, supporting the view that task design itself can shape causal-learning performance. https://pubmed.ncbi.nlm.nih.gov/38295800/
- Decision: add human transfer as a primary outcome and measure it separately from AI-agent causal accuracy. A future pilot should include baseline performance, transfer to a structurally related but visually/contextually changed topology, and a control condition that tests whether the apparent transfer is just memorized object mapping. Do not make novelty claims based on these papers alone.

#### Remaining limits
The latest hardening commits have not yet been covered by a completed CI run. The 1,000-character commitment bound remains an engineering cap, not a validated cognitive measure. Human discovery, transfer, novelty and enjoyment remain untested.


### Final Session 141 verification and architecture boundary

#### CI outcomes and diagnosis
- Runs #322 (`51677923071`) and #323 (`51677926919`) failed at the domain-test step, each with `486 passed, 1 failed`. Decoded logs identify the sole failing assertion as the old test expectation “legacy trace re-exports using current schema version” still expecting schema v3. This was a stale assertion after the schema bump, not a parser or runtime failure.
- Updated that assertion and added the first v4 profile/commitment tests. Run #324 (`51677933686`), exact test SHA `fbc8e80c9f00efb4e3d941fe5e4162f35a98b188`, completed 8/8 steps, decoded log 66,678 characters, `503 passed / 0 failed`.
- Added A-to-B initial-phase enforcement and replay/lifecycle adversarial tests. Run #326 (`51678077937`) verifies recorder hardening SHA `788d0e3922d9270a54df7ee2df5367f06efe3b8d`; it passed 8/8 steps with `503 passed / 0 failed`. This run preceded the matching test-file commit.
- Run #327 (`51678083057`) verifies exact test SHA `37fb49a5f4e0d5f73cce68ddff38cbac165dae50`; all eight steps succeeded, decoded log 67,367 characters, `511 passed / 0 failed`. The new skipped-initial-phase, envelope mismatch, missing start-profile, destination-state atomicity and lifecycle profile assertions explicitly PASS. URL https://github.com/airanpaku-commits/main/actions/runs/51678083057.
- Run #328 (`51678128799`) verifies documentation HEAD `a1194ada61914dbe44ccdb7f3b7d6ee1d42aafea`; all eight steps succeeded, decoded log 67,367 characters, `511 passed / 0 failed`. URL https://github.com/airanpaku-commits/main/actions/runs/51678128799.
- Expected malformed-JSON diagnostics remain confined to negative fixtures and are followed by PASS assertions. The grep text containing SCRIPT ERROR is workflow command text, not a Godot diagnostic. Checkout's Node.js 20 deprecation warning is non-fatal.

#### Verified architecture boundary
The live `HeldOutRoom` recorder currently starts in `holdout_transfer` and uses the lifecycle's default `generic_v1` profile. It is a standalone B-room participant trace, not yet a continuous A-to-B session. `SpatialRoom` does not currently start the shared recorder. Therefore the new A-to-B profile is available in the recorder/lifecycle API and tested in isolation, but the full experiment coordinator still needs to capture A exploration, commitment, transition to B, and B actions in one session. Do not simply set the B room to A-to-B: the recorder correctly rejects starting that profile after the exploration phase.

Decision: implement a small experiment-level coordinator/session owner that begins in A, owns the consented recorder, accepts the participant commitment before B is revealed, and hands the same recording lifecycle to the B room. Keep the B room's current generic standalone mode as a compatibility path. The coordinator must gate B reveal and all B mutation until commitment has been persisted. This is the next high-value integration task.

#### Research implication
The 2026 causal-transfer literature scan suggests that human transfer and AI-agent causal accuracy must be measured separately. See *Grounding Before Generalizing* (https://arxiv.org/abs/2604.24062), *CausalGame* (https://proceedings.mlr.press/v306/chen26l.html), and the human task-design study (https://pubmed.ncbi.nlm.nih.gov/38295800/). These are adjacent research, not proof of novelty for this prototype.


## Session 142 — CI and A-to-B integration audit

[Run #329](https://github.com/airanpaku-commits/main/actions/runs/51678249201) completed for SHA `4057c89`: all eight steps succeeded; decoded Godot 4.4.1 log reports **511 passed / 0 failed**. Current HEAD `5e23830` is a documentation-only child and is not itself covered by that run. The v4 recorder profile works in isolation, but SpatialRoom and HeldOutRoom are still opened independently. SpatialRoom has no shared recorder; HeldOutRoom starts a standalone `holdout_transfer` / `generic_v1` trace. A shared coordinator must own consent, A exploration, Commitment persistence, B reveal and same-session continuation. No runtime code changed in Session 142. See [Session 142 devlog](../../devlog/2026-12-25-session-142.md).


## Session 143 — Coordinator state-machine slice

New file: `scripts/experiment_session_coordinator.gd`. The coordinator owns consent, one A-to-B `SessionRecordingSession`, the participant event producer, commitment state and the two transitions from exploration to forecast and then holdout transfer. B cannot be revealed before the validated three-field commitment is appended.

New tests are registered in `tests/test_runner.gd`. They exercise the coordinator without instantiating either room. This is deliberately a domain-level slice, not yet the playable integration: Main navigation, SpatialRoom event capture, commitment UI, B reveal and HeldOutRoom lifecycle injection remain outstanding. Do not interpret these tests as proof that a player can complete A-to-B.

Run #330 verifies exact SHA `e596307` with 8/8 steps and 511/0. Runs #331 (coordinator file) and #332 (coordinator tests) were queued; no success is claimed for either until decoded logs are inspected. No local Godot test was run.


### CI verification addendum (2026-12-25)
- Run #331 (ID `51693523228`) verified coordinator-file SHA `f64b6f32f0727b3c8d4f7be7290f7cca1ef8872b`: job `159797495694`, all 8 steps succeeded, decoded log 67,567 characters, `511 passed / 0 failed`. This SHA preceded the coordinator test registration.
- Run #332 (ID `51693553674`) verified exact test SHA `cb89afebea3786da9e5ace364f87f1ac669082f3`: job `159797595431`, all 8 steps succeeded, decoded log 69,000 characters, final `527 passed / 0 failed`. The new coordinator assertions explicitly PASS for declined consent/no recorder, irreversible consent decision, A-to-B profile initialization, pre-commit B lock, valid/duplicate commitment, one-time reveal, same-session phase ordering and finish.
- The invalid JSON diagnostics are expected negative-fixture output; the run continued and ended with 527/0. Workflow grep text containing SCRIPT ERROR is command text, not a Godot diagnostic. actions/checkout@v4 Node.js 20 deprecation remains a non-fatal warning.
- Run #333 (ID `51693630570`) was queued for prototype documentation SHA `aed2554627b36854f6e48a811837ecc26ce4de40` when checked; no result is attributed to it yet.


### Follow-up documentation CI
- Run #333 (ID `51693630570`) verifies prototype README SHA `aed2554627b36854f6e48a811837ecc26ce4de40`: job `159797860893`, all 8 steps succeeded, decoded log 69,000 characters, `527 passed / 0 failed`. The coordinator assertions were again visible as PASS. URL https://github.com/airanpaku-commits/main/actions/runs/51693630570.
- Latest documentation commit at this update is `8cfcf6084b75c6ac7aea1cf910b7e641055c614e`. Run #334 (ID `51693674631`) for prototype README SHA `fe5308956af85c67e7e83262c49f8efb0008ca8a` was queued; it is not counted as verified.


## Session 144 — Consent visibility guard (2026-12-25)

The HeldOutRoom consent prompt previously drew before the participant-visible topology, so later drawing calls could paint the B topology over the prompt before the recording decision. The room now returns from drawing immediately after the undecided-consent prompt. A testable visibility predicate and two regression assertions cover hidden-before-decision and visible-after-explicit-no-recording-decision behavior. This is a standalone Generic room presentation fix; it does not implement Main-to-SpatialRoom-to-Commitment-to-HeldOutRoom Coordinator wiring.

Baseline CI before this change: Run #335, SHA 3bd7f7e, 527 passed / 0 failed. The Session 144 test commit e0671e1 is not yet CI-verified. See [Session 144 Devlog](../devlog/2026-12-25-session-144.md) for exact commits, evidence, limitations and next steps.


### Session 144 CI result
Run #338 verifies the consent-visibility regression tests at SHA e0671e1675a863055d7fe84b2afd5b85b19d3516: 8/8 job steps succeeded, decoded log 69,205 characters, 529 passed / 0 failed. https://github.com/airanpaku-commits/main/actions/runs/51702096444. Run #339 is still in progress for SHA 2c94790; it is not counted as verified. The latest main HEAD has advanced beyond both.


## Session 145 — Coordinator is not yet wired to scenes

Run #340 verifies exact SHA `a494317ace294a72c14395542115d27bbb52439a`: all 8 job steps succeeded; decoded log length 69,284 characters; final summary `529 passed, 0 failed`. URL: https://github.com/airanpaku-commits/main/actions/runs/51702219351. Current main HEAD `69e4684` is documentation-only after that tested SHA.

Important boundary: the Coordinator tests instantiate the state machine directly. Main still opens SpatialRoom and HeldOutRoom independently. SpatialRoom has no shared lifecycle injection and does not record its drag/strike actions. HeldOutRoom still has its own standalone Generic recording flow. Therefore the current prototype does not yet offer one continuous A-to-B participant session.

Before wiring rooms, define an explicit neutral mapping from A's semantic component IDs (`metal`, `cable`, `receiver`, `panel`) to the participant event vocabulary (`object_01`–`object_05`). Keep semantic/evaluator identifiers out of participant traces. Also distinguish successful transfer completion from abandonment/early exit in the Coordinator lifecycle.

No runtime or test changes were made in Session 145. This is a verified integration audit and no-code-progress record, not an end-to-end completion claim. See [Session 145 devlog](../../devlog/2026-12-25-session-145.md) and [technical design](../../experiments/exp-001/technical-design.md).


## Session 146 — Completion versus abandonment (2026-12-25)

A coordinator correctness issue was fixed: the previous `finish()` accepted any active state and labeled an early exit as `completed`. Successful completion now requires state `transfer`; a separate `abandon()` closes the recording with state `abandoned`. Tests cover premature finish preserving the active trace and explicit early abandonment. This does not yet persist an outcome field in the event schema; the in-memory coordinator state is distinct, and durable abandonment semantics remain unresolved.

Runtime commit: [25b4688](https://github.com/airanpaku-commits/main/commit/25b4688f7ca78008f075d36c55edb8853a877027). Test commit: [6e32e6a](https://github.com/airanpaku-commits/main/commit/6e32e6a771bf723542b6cbd741965cb53acf4741). CI lookup for the exact test SHA returned no run at documentation time; no test count is claimed for these changes. Prior verified baseline remains Run #340, 529/0 on SHA a494317.

The A-to-B screen integration remains absent: Main does not instantiate the coordinator, SpatialRoom has no injected producer, and HeldOutRoom still owns a separate Generic recorder. No end-to-end participant session is claimed.


Session 146 CI verification: Run [#343](https://github.com/airanpaku-commits/main/actions/runs/51716801564) tested exact SHA `6e32e6a771bf723542b6cbd741965cb53acf4741`. All 8 steps succeeded; decoded log length 69,477 characters; **532 passed / 0 failed**. New premature-finish and abandonment assertions passed. The current documentation commits are descendants of the tested code SHA; no runtime/test changes followed it.


## Session 147 — Durable outcomes and transfer measurement

Run #345 verifies current main HEAD `61d046b68252ec6619e4a430366b6c266646fcc4`: all 8 job steps succeeded, decoded log 69,476 characters, `532 passed / 0 failed`. The Coordinator's early-finish and abandonment assertions pass. See [Run #345](https://github.com/airanpaku-commits/main/actions/runs/51716891367) and [Session 147 devlog](../../devlog/2026-12-25-session-147.md).

A further source audit found that abandonment is not yet durable: Coordinator state becomes `abandoned`, but `SessionRecordingSession.finish()` only returns the recorder and closes the active flag. No terminal outcome is appended to the exported trace. Do not treat a closed trace as a completed experiment. A versioned `completed` / `abandoned` / `failed` contract must be designed against v4 validation, replay and legacy migration before scene integration.

Research measurement is also sharpened: measure first B prediction/intervention before B-specific feedback as the primary immediate-transfer outcome; keep eventual solution/attempts as secondary outcomes and compare with a matched no-A baseline. This remains a design decision, not a tested participant result.

## Session 148 — Durable terminal outcomes

The recorder and lifecycle persist a one-shot `session_ended` event with outcome `completed`, `abandoned`, or `failed`. A completed outcome is only valid after entering `holdout_transfer`; early participant exit is recorded as abandoned. Replay checks the event-derived outcome, and legacy v1-v3 traces remain readable without invented terminal metadata. Runtime commits: `71e0d84`, `4ff4e1f`, `2018597`; tests: `b4b8e17`. CI has not yet reported a run for the test SHA. See [Session 148 Devlog](../../devlog/2026-12-25-session-148.md).



Session 148's first CI run exposed a regression: generic sessions were incorrectly forced to complete only in holdout_transfer. This is corrected so the phase restriction applies only to `a_to_b_transfer_v1`; producer trace-count assertions now include `session_ended`. Run #350 on `b4b8e17` failed with 539 passed / 5 failed. Corrected test SHA `ec62f99` has not yet been verified by CI. See [Session 148 Devlog](../../devlog/2026-12-25-session-148.md).



Run #353 on `ec62f99` failed with 532 passed / 3 failed due to test expectations: terminal event count, A-to-B transfer phase before completion, and using the A-to-B profile for the premature-completion test. These are corrected in `1088ae8`; no result is yet claimed for that SHA. See [Session 148 Devlog](../../devlog/2026-12-25-session-148.md).



Session 148 final CI: Run [#355](https://github.com/airanpaku-commits/main/actions/runs/51732076543) tested exact Runtime/test SHA `1088ae8`. All 8 job steps succeeded; decoded log 70,850 characters; **547 passed / 0 failed**. Terminal outcome persistence, replay and profile-scoped completion tests passed. Later changes are documentation-only.


## Session 149 — A-to-B integration boundary (2026-12-25)

Verified Run #355 tests SHA `1088ae8`: all 8 steps succeeded, decoded log 70,850 characters, **547 passed / 0 failed**. It verifies domain-level Coordinator and durable terminal-outcome behavior only.

Current-main source inspection confirms Main still opens SpatialRoom and HeldOutRoom independently. SpatialRoom has no Coordinator/Recorder/ParticipantEventProducer injection. HeldOutRoom still creates a separate standalone `holdout_transfer` recording. `project.godot` has no persistent session owner. Thus no continuous participant A→commitment→B path exists yet; domain tests must not be described as end-to-end playability.

No Runtime/test changes were made in Session 149. This is a verified no-code-progress audit. Next implementation: a dedicated consented A-to-B entry route, persistent session owner, explicit versioned mapping from A semantic IDs to participant-neutral IDs, A-room event capture with displayed-observation parity, commitment UI, and same-lifecycle B injection. See [Session 149 Devlog](../../devlog/2026-12-25-session-149.md).


## Session 150 — B-room recording exists; shared A-to-B does not

HeldOutRoom already has a consent-gated standalone recording path and a scene-level integration test for consent, accepted/rejected/cancelled drag, pickup-time timestamps, displayed qualitative observations, evaluator/raw-physics exclusion and JSON round-trip. This is the existing Generic standalone mode, not an A-to-B session.

SpatialRoom still has no injected recorder/producer. Main still launches A and B independently. The Coordinator is not instantiated by the scenes, and HeldOutRoom creates its own recorder instead of receiving the A-to-B lifecycle. Next implementation is a persistent session owner, explicit versioned semantic-to-neutral ID mapping, A-room event capture and commitment-gated B injection. Preserve standalone Generic B mode and separate export consent. CI Run #358 verified SHA `8d6ca5c`, 8/8 steps, decoded log 70,770 chars, 547 passed / 0 failed; the current documentation HEAD is not covered. See [Session 150 Devlog](../../devlog/2026-12-25-session-150.md).


## Session 151 — Shared-session integration re-audit

Run #359 verifies prior main SHA `2f42d45` with 8/8 steps and **547 passed / 0 failed** (Godot 4.4.1; decoded log 70,771 chars). Current source still has no continuous A-to-B route: Main launches rooms independently, SpatialRoom has no injected lifecycle, Coordinator is not scene-owned, and HeldOutRoom's tested recorder remains standalone Generic mode. No Runtime/test changes were made in Session 151. See [Session 151 Devlog](../../devlog/2026-12-25-session-151.md). Next: a persistent owner, versioned neutral-ID mapping, A event capture, and injected B mode using the same Recorder; preserve standalone B and separate export consent.


## Session 152 — Shared identity boundary (2026-12-25)

Run [#360](https://github.com/airanpaku-commits/main/actions/runs/51754830921) verifies exact SHA `dd5387575c71076179698216c2c7666913270325`: 8/8 steps, decoded log 70,849 characters, **547 passed / 0 failed** (Godot 4.4.1).

Current code audit: `main.gd` opens A/B independently; `spatial_room.gd` has no injected recorder/producer; `experiment_session_coordinator.gd` is not instantiated by a scene; `held_out_room.gd` creates its own consented Generic recorder. `project.godot` has no Autoload.

A contains four semantic components but five port vertices (the cable has two ports). The future mapping must separate component IDs from port IDs and must not infer a fifth A object from the vertex count. The next change is a versioned mapping contract plus a persistent owner and injected B mode; preserve standalone Generic recording. No Runtime/test change in Session 152. See [Session 152 Devlog](../../devlog/2026-12-25-session-152.md).


## Session 153 — Endpoint-level action identity (2026-12-25)

Run [#361](https://github.com/airanpaku-commits/main/actions/runs/51762576883) tests exact SHA `62dc986`: 8/8 steps, decoded log 70,776 characters, **547 passed / 0 failed**. This is the last verified code SHA; Session 153 changed documentation only.

New integration constraint: SpatialRoom's cable has two distinct ports (`end_a`, `end_b`) on one component. The participant projection uses a different neutral port vocabulary, while ParticipantEventProducer currently stores only object IDs in action attempts. A component-only record cannot distinguish the endpoint changed. The next implementation must version and validate neutral object+port endpoint pairs and preserve source/target identity without exposing semantic/evaluator IDs. See [Session 153 Devlog](../../devlog/2026-12-25-session-153.md).


## Session 154 — Endpoint fidelity correction (2026-12-25)

Run [#362](https://github.com/airanpaku-commits/main/actions/runs/51770123765) verifies exact SHA `65ae31a`: 8/8 steps, decoded log 70,770 chars, **547 passed / 0 failed**. The later checkpoint `15f4398` is not covered.

New audit finding: standalone HeldOutRoom recording currently reduces a drag to source/target component IDs. The input handler knows both ports, but `record_drag_resolution` does not accept them; ParticipantEventProducer's attempt payload contains only object_ids. Thus distinct ports on one component are not distinguishable in the existing B trace. The future A route is also uninstrumented. The 547 existing tests do not establish endpoint-level fidelity.

Next: versioned neutral endpoint-pair events, strict object/port validation, legacy replay preservation, and tests for distinct ports, unknown pairs, endpoint order and JSON round-trip. Then shared A/B session owner. See [Session 154 Devlog](../../devlog/2026-12-25-session-154.md).


## Session 155 — Endpoint-level participant traces (2026-12-25)

Schema-v4 action attempts now allow optional neutral `source_endpoint` and `target_endpoint` objects containing exactly `object_id` and `port_id`. The Producer validates object-specific allowed ports. HeldOutRoom passes the exact source/target ports; cancellation stores only the source endpoint. Existing traces without endpoint fields remain unchanged. The matching code/test SHA `481b777` has Run #367 queued; no new test result is claimed. See [Session 155 Devlog](../../devlog/2026-12-25-session-155.md).


### Session 155 CI correction

Run #367 failed on `481b777` with **550 passed / 3 failed**. The endpoint test inserted a valid attempt at elapsed time 4 before existing resolution/observation events at 2/3, violating monotonic event chronology. The fixture was moved after those events. Run #369 targets fix SHA `c8b90eb` and was queued at the latest check; no pass result is claimed.


### Session 155 second CI correction

Run #369 tested `c8b90eb`: **552 passed / 1 failed**. Only the Producer test's final event count was stale (new endpoint attempt plus terminal event = 6). Endpoint pair and HeldOutRoom endpoint assertions passed. Corrected in `9dd3df`; matching CI has not yet been observed.


### Session 155 endpoint CI result

Run #371 verifies exact test SHA `9dd3df4`: 8/8 steps succeeded, decoded log 71,360 chars, **553 passed / 0 failed**. Source/target ports, invalid pair rejection, and cancelled source-only endpoint recording are explicitly PASS. Runs #367/#368 failed on test event chronology; #369/#370 failed on the stale final count. Later docs-only commits are not covered.


## Session 156 — A-side identity boundary

Added an explicit SpatialRoom semantic-endpoint to participant-neutral endpoint adapter. Both cable ends remain distinct after mapping; unknown semantic ports are rejected. Adapter tests cover drag recording, displayed qualitative observations, order preservation and semantic-ID exclusion. This does not yet wire live SpatialRoom input or create a continuous A-to-B session. See [Session 156 Devlog](../../devlog/2026-12-25-session-156.md).


Session 156 CI note: Run #374 exposed one false-positive test assertion (substring `cable` matched the allowed intent `reattach_cable`). The assertion was narrowed to exact JSON-quoted semantic identifiers; corrected test SHA awaits CI. The failed run was 565 passed / 1 failed, not a pass. See [Session 156 Devlog](../../devlog/2026-12-25-session-156.md).


Session 156 final CI: Run [#376](https://github.com/airanpaku-commits/main/actions/runs/51792310884) verifies exact SHA `adec79dd`: 8/8 steps, 72,768-character decoded log, **566 passed / 0 failed**. A-side neutral endpoint mapping and adapter event tests pass. See [Session 156 Devlog](../../devlog/2026-12-25-session-156.md).

## Session 157 — Persistent session owner

Added the `ExperimentSessionOwner` Autoload to hold one Coordinator/Producer outside replaceable room nodes. It has explicit consent, active-only producer access, elapsed time, commitment/B/transfer/terminal forwarding and a reset guard. Tests cover decline, stable producer identity across room-node replacement, abandonment and full A-to-B Coordinator completion.

This does not yet create a visible consent prompt or connect SpatialRoom's live input. Run #383 is testing exact runtime/test SHA `e915384` and was in progress when documented; no passing count is claimed. Baseline Run #377 verifies `c5aa6de` only (566/0). See [Session 157 Devlog](../../devlog/2026-12-25-session-157.md).


Session 157 verification: Run [#383](https://github.com/airanpaku-commits/main/actions/runs/51799483061) verifies exact runtime/test SHA `e915384`: all 8 steps succeeded; decoded log 74,135 characters; **579 passed / 0 failed**. The 13 new session-owner lifecycle assertions pass. The later documentation commits are not covered. See [Session 157 Devlog](../../devlog/2026-12-25-session-157.md).


## Session 158 — Live A consent and recording

SpatialRoom now hides the participant topology until a visible Y/N recording decision. Y starts the persistent Autoload owner and injects its producer; N allows unrecorded play. Live touch/mouse drag attempts and resolutions, Escape cancellation and the qualitative categories used by the displayed Strike observations are routed through the neutral endpoint adapter. Backspace abandons an active A recording.

Run [#395](https://github.com/airanpaku-commits/main/actions/runs/51807915946) verifies exact SHA `488a6c3`: 8/8 steps succeeded, decoded log 75,409 characters, **592 passed / 0 failed**. The new tests cover live touch drag, cancellation, Strike observation recording, consent and semantic-ID exclusion. See [Session 158 Devlog](../../devlog/2026-12-26-session-158.md).

This is not yet a complete A-to-B flow: Commitment UI, B reveal through the owner, same-recorder HeldOutRoom injection, separate export consent and human pilot remain outstanding.

## Session 159 — A-to-B integration audit

Verified on main: the Main menu's direct B button bypasses A/Commitment; HeldOutRoom creates its own SessionRecordingSession/Producer rather than accepting the A Owner; and the Owner finish path does not persist through SessionTraceStore. The current recording is therefore in-memory only, not a verified durable export. The schema already supports a one-time three-field model commitment and gates the forecast phase. Next work is the A research route, Commitment UI, injected-owner B mode, pre-feedback forecast, and separately consented durable export.

Run [#396](https://github.com/airanpaku-commits/main/actions/runs/51808077738) verifies exact HEAD ce638ae: 8/8 steps, 75,402-character decoded log, **592 passed / 0 failed**. No Runtime changes were made in Session 159. See [Session 159 Devlog](../../devlog/2026-12-26-session-159.md).


## Session 160 — separately consented trace save

The persistent owner retains the terminal recorder after finish/fail/abandon. Callers may then explicitly invoke `save_completed_trace(true)`; a false decision writes nothing. The owner can load the saved trace through SessionTraceStore for validation. Active-session save is rejected. Tests use the existing MemoryTraceFileSystem fake and compare the exact restored event sequence.

This is an API and deterministic orchestration test, not yet a player-facing export UI or a real-filesystem test of the owner path. Recording consent remains separate from export consent. Run [#400](https://github.com/airanpaku-commits/main/actions/runs/51822276242) verifies exact test SHA `3161f16`: 8/8 steps succeeded, decoded log 76,493 characters, **604 passed / 0 failed**. Owner export consent, durable save and exact read-back assertions pass. Two expected malformed-JSON negative fixtures emit parser errors; no script error. See [Session 160 Devlog](../../devlog/2026-12-26-session-160.md).


A follow-up test now exercises Owner→SessionTraceStore on the real user:// filesystem: terminal session, affirmative save, reload, exact event/terminal comparison and fixture deletion. Added at `97c4f87` and verified by [Run #403](https://github.com/airanpaku-commits/main/actions/runs/51822481163): 8/8 steps, decoded log 77,355 characters, **614 passed / 0 failed**. Real filesystem save, reload, event equality and cleanup pass. See [Session 160 Devlog](../../devlog/2026-12-26-session-160.md).


## Session 161 — fail-closed owner availability

If ExperimentSessionOwner is unavailable, SpatialRoom keeps the consent gate closed. Y cannot proceed; N explicitly chooses an unrecorded demo. This removes the silent fail-open fallback. Runtime/test commit `d177963`; push CI pending. See [Session 161 Devlog](../../devlog/2026-12-26-session-161.md).


## Session 161 — fail-closed owner availability
If ExperimentSessionOwner is unavailable, SpatialRoom keeps the visible consent gate closed. Y fails without unlocking the room; N explicitly selects the unrecorded demo. Runtime/test commit `d177963`. Run [#406](https://github.com/airanpaku-commits/main/actions/runs/51829124897) verifies exact SHA `d177963`: 8/8 steps, decoded log 77,637 characters, **617 passed / 0 failed**. See [Session 161 Devlog](../../devlog/2026-12-26-session-161.md).


### Session 162 — honest standalone labels

The direct HeldOutRoom route is a standalone B demo and does not inherit A's Commitment or Recorder. The Main vibration panel is a separate local rules demo. Neither is evidence of A-to-B transfer. Session 162 label correction commit: `fe578ab`. CI for that commit is pending at documentation time. See [Session 162 Devlog](devlog/2026-12-26-session-162.md).


### Session 162 CI correction

Run [#409](https://github.com/airanpaku-commits/main/actions/runs/51836195060) tested the exact UI-label Runtime commit `fe578ab43dab96d45814dad447fb5b0b4cecc9fd`. All steps except `Run domain tests` succeeded; decoded job log length was 77,725 characters. Result: **616 passed / 1 failed**. The single failure was a stale Main-scene test expecting the old misleading text `転移実験 B`; the runtime label change itself loaded and the remaining 616 assertions passed. The two JSON parser errors were the known malformed-input fixtures. Corrected the assertion to require `B単独デモ` and the explicit A-Commitment non-inheritance wording in test commit `10771425f6a6de7599954b609275dfc74511484f`. At the time of this update, commit-scoped push-run lookup had not yet returned a run for `10771425`; its CI result is unverified. No pass claim is made for the corrected test SHA.


### Session 162 corrected CI result

Run [#411](https://github.com/airanpaku-commits/main/actions/runs/51836259931) verifies exact corrected Runtime/test SHA `10771425f6a6de7599954b609275dfc74511484f`. Job `160256354995`; all eight steps succeeded (Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job). Decoded Godot 4.4.1 log length: 77,557 characters. Final result: **617 passed / 0 failed**. The corrected Main-scene assertion explicitly checks the standalone B wording and states that A's Commitment is not inherited. The only `SCRIPT ERROR:` occurrences are the workflow's grep command text; no actual script-error diagnostic appears. The two JSON parser errors from deliberately malformed-input fixtures remain expected. Checkout Node.js 20 deprecation warning is non-fatal. This verifies the corrected Runtime/test commit `10771425`; later documentation-only commits are not covered. URL: https://github.com/airanpaku-commits/main/actions/runs/51836259931.


## Session 163 — Commitment UI and shared B recorder

The A research route now exposes Commitment via C. A separate scene collects causal claim, alternative hypothesis, and counterfactual; only a valid one-time Commitment is appended before B is revealed. HeldOutRoom accepts the same owner only after a one-time authorization, then reuses the same SessionRecordingSession and ParticipantEventProducer. Standalone B remains independent. The new scene-level integration tests verify invalid/valid Commitment, lock/unlock, same session ID and object identity, authorization consumption, unauthorized direct-entry rejection, and B events in the A trace.

Run [#416](https://github.com/airanpaku-commits/main/actions/runs/51843796954) verifies exact Runtime/test SHA `29822b0`: 8/8 steps, 79,218-character decoded Godot 4.4.1 log, **632 passed / 0 failed**. Two expected malformed-JSON fixture errors; no GDScript script error. See [Session 163 Devlog](../../devlog/2026-12-26-session-163.md).

Important: B is not yet blind. Its topology and feedback appear before any explicit forecast; no `forecast_committed` event or `holdout_transfer` transition is wired into the player-facing path. Do not interpret the current integrated trace as evidence of causal transfer. The next implementation must enforce pre-feedback forecasts and separate first intervention from later adaptation.


## Session 164 — pre-feedback B forecast

Injected B now opens a five-target forecast gate before revealing its topology or observations. Each neutral target requires a categorical prediction (none/weak/medium/strong). Only after all five are committed does the owner append `forecast_committed`, transition to `holdout_transfer`, and allow B interaction. Recorder/replay enforce the same order under `a_to_b_transfer_v2`; `a_to_b_transfer_v1` remains compatible with its earlier lifecycle. B action attempts are tagged first intervention attempt vs later adaptation attempts, with accepted/rejected resolution retained separately.

Run [#420](https://github.com/airanpaku-commits/main/actions/runs/51850759257) verifies exact Runtime/test SHA `468e363d4c59a69fa8c7193d11ee7dc761e2c18e`: 8/8 steps, 81,425-character decoded log, **657 passed / 0 failed**. Earlier failures #418 (duplicate method parse error) and #419 (two legacy v1 lifecycle assertions) are documented in [Session 164 Devlog](../../devlog/2026-12-26-session-164.md).

Limitations: current stage labels the first action attempt, not necessarily the first accepted topology change; terminal comparison/export UI, crash recovery, fingerprint parity and human pilot remain outstanding.


### Final documentation HEAD CI verification

Run [#421](https://github.com/airanpaku-commits/main/actions/runs/51850934094) verifies exact documentation HEAD `771b69b920ade5294e06e01257b980dfb71d5c2c`. Job `160303357794`; all eight steps succeeded; decoded Godot 4.4.1 log 81,506 characters; **657 passed / 0 failed**. The two JSON Parse errors are the known malformed-input negative fixtures. No actual GDScript script-error diagnostic appears. This closes CI verification for Session 164 documentation HEAD.


### Session 165 — intervention outcome semantics and live A fingerprint

New A-to-B sessions use `a_to_b_transfer_v3`. A rejected B attempt is recorded as `rejected_attempt` and does not consume the first accepted intervention. The first accepted B topology operation is classified on its resolution as `first_accepted_intervention`; later accepted operations are `adaptation`. Legacy v2 attempt-time tags and counter semantics remain supported and have a replay regression test.

A's session-start topology fingerprint is now built from the actual live graph projection after mapping semantic component/port endpoints to neutral participant identities. The fingerprint test confirms parity with the session-start event and sensitivity to a changed participant-visible edge.

Run [#439](https://github.com/airanpaku-commits/main/actions/runs/51857652214) verifies exact Runtime/test SHA `a6bec68b53d8b09f1b31f38de16039c1bafc3d4b`: all 8 steps succeeded, decoded log 83,363 characters, **676 passed / 0 failed**. Run #438 also passed 676/0. Earlier failures #428–#437 and their fixes are recorded in [Session 165 Devlog](../../devlog/2026-12-26-session-165.md).

Limitations: the terminal forecast-vs-outcome summary and player-facing export consent are not implemented; export consent remains API-level. Active-session crash recovery and human pilot remain outstanding. The accepted-intervention stage relies on controller resolution status rather than an independent full-graph diff.


### Session 166 — terminal review design

The next UI should compare the immutable five-target forecast with only the participant-visible B observations that were actually recorded. Missing observations must be shown as “not observed”, not scored as “none”. Exact categorical matches are the primary descriptive measure; ordinal distance may be secondary but is not a probability calibration or proof of causal understanding. Rejected attempts, first accepted intervention and later adaptations remain separate. Any post-feedback belief revision is a new event and cannot overwrite the original forecast. Export consent remains a separate terminal decision and must be followed by confirmed save/read-back before success is shown. No runtime changes or new tests were made in Session 166. See the Session 166 Devlog and technical design for research sources, alternatives, limitations and next steps.


## Session 167 — terminal review and export decision

Injected B now has an F-key completion path that finishes the shared A-to-B owner and opens a terminal review. The review freezes the five original categorical forecasts and compares each only with the first participant-visible observation recorded for that target after the forecast and during holdout_transfer. Later observations do not replace the first comparison. Targets without an observation are shown as unobserved and excluded from the exact-match denominator. The screen separately counts rejected attempts, the first accepted intervention and later adaptations.

The forecast vocabulary uses weak while the participant observation DTO uses low for the same displayed label “弱い”; the review maps weak to low for comparison only. Stored trace values are unchanged. Exact matches are descriptive observation agreement, not proof of causal understanding.

Export is a separate decision from recording consent. Declining does not call save. Accepting saves through the existing owner API, reloads the trace and compares the complete ordered event list before showing confirmation. A failed save or read-back does not display success and leaves a retry path.

Session 167 commits: runtime 261fa69, tests 2cf09e6, UI label polish 56001fa, technical design e3a5d50. A deterministic review-builder test was added. No CI result is yet available for the new test SHA; Run #440's 676/0 result verifies only the older SHA f84f109. Do not claim Session 167 is tested until an Actions run for 2cf09e68de28ba1ef28458e956355da149fa7020 (or a descendant containing it) is inspected. See the Session 167 Devlog for the exact verification state and limitations.


### Session 167 CI verification
Run [#443](https://github.com/airanpaku-commits/main/actions/runs/51870477646) verifies exact test SHA `2cf09e68de28ba1ef28458e956355da149fa7020`: 8/8 steps succeeded, decoded Godot 4.4.1 log 83,865 characters, **682 passed / 0 failed**. Run [#444](https://github.com/airanpaku-commits/main/actions/runs/51870509925) verifies UI polish SHA `56001fa64be8f6af78f83fa585b9c86faa565f66` with the same 8/8 and 682/0. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic. Checkout Node.js 20 deprecation warning is non-fatal. Later documentation commits are not covered. The UI handlers themselves still need direct scene-level tests and a human playthrough.


## Session 169 — Export decision consistency

The terminal export UI now treats consent as a monotonic participant decision: decline finalizes no-export and disables both choices; affirmative consent disables decline immediately; persistence/read-back failures keep retry available; successful exact read-back finalizes export and disables save. A later callback cannot contradict the earlier choice.

Runtime: 21835e47dc2de564b71c5129e2bc8e9fe55811b5.
Callback tests: be66434b854b47c8ad4564e70d2be4784c97b9d3.
Run #448 ID 51883644845 targets that exact test SHA; job 160408644752 was queued at the last check. Test count and conclusion remain pending; no success is claimed.

The new callback test exercises F-key completion, decline/no-write, rejection of a later save after decline, transient write failure, retry, exact read-back success, and rejection of a later decline after affirmative consent. Read-back failure injection and full Main-to-export scene traversal remain outstanding.

### Session 169 verified CI
Run #448 ID 51883644845 verifies exact test SHA be66434b854b47c8ad4564e70d2be4784c97b9d3; job 160408644752; 8/8 steps succeeded; decoded Godot 4.4.1 log 85,953 characters; 707 passed / 0 failed. Explicit callback assertions passed for F-key terminal activation, decline/no-write, transient write failure/retry, exact read-back success and post-decision callback rejection. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic. Node.js 20 checkout deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51883644845. Later documentation commits are not covered.


## Session 170 — Export read-back failure test (2026-12-26)

Added a UI-callback regression test that injects failure on the final trace read after the save has completed. The test checks that affirmative consent is retained, verification success is withheld, retry remains available, decline is disabled, and a later retry succeeds. Runtime unchanged. Test commit: `1760823a23c6b694cc7275074c0a7f7581da87f8`. Exact push-triggered Actions lookup returned no run at the time of this update; the new test is unverified. Previous baseline [Run #448](https://github.com/airanpaku-commits/main/actions/runs/51883644845) verifies SHA `be66434...` with 707 passed / 0 failed, not this commit. See [Session 170 Devlog](../../devlog/2026-12-26-session-170.md).


### Session 170 verified CI
[Run #451](https://github.com/airanpaku-commits/main/actions/runs/51890094369) verifies exact test commit `1760823a23c6b694cc7275074c0a7f7581da87f8`: all 8 job steps succeeded, decoded Godot 4.4.1 log 86,985 characters, **719 passed / 0 failed**. The read-back-failure UI test confirms affirmative consent remains granted, verification success is withheld, retry remains available and decline remains disabled; retry then verifies the trace. Expected malformed-JSON fixture errors and non-fatal checkout Node.js 20 deprecation warning remain. Later documentation commits are not covered. See [Session 170 Devlog](../../devlog/2026-12-26-session-170.md).



## Session 171 — Evaluator sentinel boundary test (2026-12-26)

The test runner now attempts evaluator-only sentinel injection into action and observation event payloads, checks atomic rejection, passes a sentinel-tainted copy to the terminal review builder and verifies the review DTO omits it, then exports/reloads the canonical trace and checks the serialized file excludes the sentinel. This is test-only; runtime is unchanged. Test commit: `54e36375ea94b478215fd61a408857d9e2d616d3`. Run #454 was still in progress when documented. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 CI failure and correction

Run #454 (https://github.com/airanpaku-commits/main/actions/runs/51897051213) tested `54e36375ea94b478215fd61a408857d9e2d616d3`: 7/8 steps succeeded; the domain-test step failed with **733 passed / 1 failed**. The sole failure was a test-fixture vocabulary mismatch: observation producer accepts `none/low/medium/strong`, while the new test used forecast label `weak`. Corrected both the invalid-payload case and valid observation to `low` so the test isolates the unknown evaluator-field rejection. Fix commit: `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`. Its matching push workflow lookup had no run at the last poll; no result is claimed yet. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 verified CI result

[Run #456](https://github.com/airanpaku-commits/main/actions/runs/51897167371) checks SHA `4212b832362a6896d39237ec1206e59c42a6bda9`, three commits ahead of and descending from the corrected test commit `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`. Job `160451922791`; all 8 steps succeeded; decoded Godot 4.4.1 log 88,353 characters; **734 passed / 0 failed**. Explicit PASS lines verify evaluator sentinel rejection, terminal review exclusion, export exclusion, reload and exact event equality. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic; checkout Node.js 20 deprecation warning is non-fatal. The subsequent documentation HEAD is not claimed as covered by this run. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


### Session 171 direct test-SHA verification

[Run #457](https://github.com/airanpaku-commits/main/actions/runs/51897246349) verifies the exact corrected test SHA `55d36f1f1fc9fe5e85820f8e4d4c021b5e758aed`: job `160452173431`, all 8 steps succeeded, decoded Godot 4.4.1 log 88,349 characters, **734 passed / 0 failed**. Explicit PASS lines cover sentinel rejection, terminal-review exclusion, export exclusion, reload and exact event equality. Two malformed-JSON negative fixtures emit expected parser errors; no actual GDScript script-error diagnostic; checkout Node.js 20 deprecation warning is non-fatal. Run #458 was in progress on a later documentation SHA when recorded; the current root README HEAD is not claimed covered. See [Session 171 devlog](../../devlog/2026-12-26-session-171.md).


## Session 172 — Full Main-to-export scene integration test (2026-12-26)

Added a SceneTree test that drives the real Main research-session button, A consent/navigation inputs, Commitment submit button, injected B forecast submit button, B observation/completion inputs and export button. It verifies same-Autoload-Owner continuity, saves to the real `user://` trace store, reloads and compares the exact ordered events, then removes the isolated trace fixture.

Test-only commit: `63dccd56c58778b37bb8688114ea9575e49c3fad`. No Runtime change. Run #460 (ID 51902790130), job `160469917165`, was queued at documentation time; no test count is claimed. Prior Run #459 verifies a different SHA (`83f5586...`) with 734 passed / 0 failed. See [Session 172 Devlog](../../devlog/2026-12-26-session-172.md).

The traversal currently does not perform a physical A topology edit or accepted B intervention within the same test; those remain separate regression tests. Post-feedback belief revision and human pilot remain outstanding.


### Session 172 CI failure and Runtime correction

Run #460 checked exact scene-test SHA `63dccd56c58778b37bb8688114ea9575e49c3fad`; 7/8 steps succeeded. The test runner printed 750 passed / 0 failed and all new end-to-end assertions passed, but the job correctly failed due to a real script error: SpatialRoom called `get_viewport().set_input_as_handled()` after changing scenes, when the old node was already detached. Fixed in `1ef18d6e3c27973d230674cbf94ec4be5f061808` by handling the C-key input before scene replacement. Run #462 (ID 51902869059), exact fix SHA, job `160470176385`, was in progress at documentation time; no pass count is claimed. See [Session 172 Devlog](../../devlog/2026-12-26-session-172.md).


## Verified Runtime-fix CI result
- Run #462 (ID 51902869059) verifies exact Runtime SHA `1ef18d6e3c27973d230674cbf94ec4be5f061808`; job `160470176385`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 job log: 89,956 characters. Final summary: **750 passed / 0 failed**. The actual Main → A → Commitment → injected B → forecast → observation → F-key terminal → explicit export → real `user://` read-back → exact event equality → fixture deletion path passed. No actual GDScript `SCRIPT ERROR:` diagnostic remains.
- The two malformed-JSON negative-fixture Parse JSON errors are expected; checkout Node.js 20 deprecation warning is non-fatal.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51902869059.
- Run #462 verifies the Runtime fix and test already present at that SHA, not subsequent documentation commits.


### Session 173 — one-traversal physical A/B interaction test

The full Main-to-export scene test now sends a real touch drag through A's input handler and records an A observation before Commitment, then sends a real mouse drag through B's input handler after the blind forecast and verifies the first accepted intervention classification. The existing explicit export, real `user://` read-back, exact event equality and cleanup remain in the same traversal. This is test-only; production Runtime and event schema are unchanged. Exact test SHA: `61c858c4a50387e3ee14281c86527cc35d042d51`. Run #465 was in progress at documentation time; no pass count is claimed. See [Session 173 Devlog](../../devlog/2026-12-26-session-173.md).


### Run #465 — exact physical A/B interaction test verification
- Run #465 (ID `51908829049`) verifies exact test SHA `61c858c4a50387e3ee14281c86527cc35d042d51`; job `160489125849`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 90,299 characters. Final summary: **753 passed / 0 failed**. The added assertions for accepted physical A drag before Commitment, A observation before Commitment, and accepted physical B drag classified `first_accepted_intervention` after forecast passed. No actual GDScript `SCRIPT ERROR:` or `ERROR: Failed to load script` diagnostic; the only matching text is the CI shell's grep command. The two malformed-JSON negative-fixture Parse JSON errors remain expected; checkout Node.js 20 deprecation warning is non-fatal.
- Run URL: https://github.com/airanpaku-commits/main/actions/runs/51908829049.
- This run verifies the exact test commit, not later documentation commits.


### Run #466 — prototype documentation descendant CI
- Run #466 (ID `51908898434`) verifies prototype README commit `c1e768cc4ab42d72d8c232c9529ea3bcb1ccd2bc`, a documentation descendant of the exact test commit `61c858c4a50387e3ee14281c86527cc35d042d51`; job `160489349172`; all 8 steps succeeded.
- Decoded Godot 4.4.1 log: 90,218 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the matching `SCRIPT ERROR` string appears only in the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51908898434.
- Run #466 verifies the descendant prototype README SHA, not the then-current root README or later documentation commits.


### Run #467 and current documentation workflow status
- Run #467 (ID `51908938519`) verifies prototype README descendant SHA `6575cd92e5876c07db3906b9d676c3be8fc6c5ed`; job `160489474829`; all 8 steps succeeded. Decoded Godot 4.4.1 log: 90,220 characters; **753 passed / 0 failed**. The actual A touch drag, A observation, B mouse drag and `first_accepted_intervention` assertions passed. No actual GDScript script-error diagnostic; matching text only appears in the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51908938519.
- Run #468 (ID `51908982513`) verifies prototype README descendant SHA `575d7f136a86f208eb134da2c4b3e5bf4ab190b8`; job `160489612801`. At the last poll Set up job, Checkout and Install Godot succeeded; Verify project import remained in progress and later steps were pending. No result or test count is claimed. URL: https://github.com/airanpaku-commits/main/actions/runs/51908982513.
- Current documentation HEAD at the time of this update is after Run #468's tested SHA; it is not claimed CI-covered. Repository-wide Actions REST enumeration is available and showed #468 as the newest run at the last poll.


### Run #468 verified; Run #469 pending
- Run #468 (ID `51908982513`) verifies exact prototype README SHA `575d7f136a86f208eb134da2c4b3e5bf4ab190b8`; job `160489612801`; all 8 steps succeeded. Decoded Godot 4.4.1 log: 90,226 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the only matching text is the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51908982513.
- Run #469 (ID `51909037680`) verifies exact prototype README SHA `5b39bb87dd903a7b965f00296808fa2ab4b95b2a`; job `160489790245`. At the last poll Set up job, Checkout and Install Godot succeeded; Verify project import remained in progress and later steps were pending. No test result is claimed. URL: https://github.com/airanpaku-commits/main/actions/runs/51909037680.


### Run #470 — latest verified prototype README descendant
- Run #470 (ID `51909088667`) verifies exact prototype README SHA `aeb5f13369de14c39eaffe0febdde308902a2664`; job `160489952421`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 90,299 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the only matching `SCRIPT ERROR` text is the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51909088667.
- Run #470 verifies the prototype README descendant SHA, not the later root README HEAD. Current root HEAD is not claimed CI-covered.


### Run #471 — verified latest prototype README descendant
- Run #471 (ID `51909164383`) verifies exact prototype README SHA `b3cbba27caa79bcb6f8e4bf46e23722d20c26abd`; job `160490200230`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 90,299 characters; **753 passed / 0 failed**. No actual GDScript script-error diagnostic; the only matching `SCRIPT ERROR` text is the CI grep command. URL: https://github.com/airanpaku-commits/main/actions/runs/51909164383.
- Run #471 verifies the prototype README descendant SHA, not the later root README HEAD.


### Session 174 — post-feedback belief revision

The recorder now supports schema v5 `belief_revised` events. A revision is appended only in v3 `holdout_transfer`, references the original Commitment sequence and one or more earlier B observation sequences after the frozen forecast, and receives a monotonic revision index. The revised causal claim, alternative hypothesis and counterfactual are separate fields; original Commitment and Forecast payloads are not modified. Unknown/evaluator-only fields and A-only or pre-observation references are rejected. Schema v1–v4 traces remain readable; v4 traces preserve their protocol profile and cannot contain the v5-only event.

The Owner API is implemented, with tests for multiple revisions, immutable originals, strict references, unknown-field rejection, JSON replay and v4 compatibility. Player-facing revision capture and full scene integration are not implemented yet.

Run #482 verifies exact SHA `3d3797e1061bcc0d701d366b1fa97faea1d054ce`; all 8 steps succeeded; Godot 4.4.1; 92,304-character decoded log; **775 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51915544910. Earlier failures and fixes are recorded in [Session 174 Devlog](../../devlog/2026-12-26-session-174.md).


## Session 175 — Player-facing belief revision

The F-key now opens an optional post-feedback revision stage before terminal closure. The original Commitment is shown as immutable; the player selects one or more B observation events as evidence and enters a revised causal claim, alternative hypothesis and counterfactual. The revision is appended through the existing schema-v5 Owner API before the session is finished. Skipping is allowed. The full scene test covers revision, original Commitment/Forecast immutability, terminal review, explicit export and exact real-filesystem read-back. Run #485 verifies exact test SHA `9229960fc4beb286e964b3a4842b7ffd5929d767`; all 8 steps succeeded; 93,355-character decoded Godot 4.4.1 log; **785 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51921619196. Run #484 exposed stale UI tests that expected immediate terminal review; they were updated to skip the new optional stage. See [Session 175 Devlog](../../devlog/2026-12-26-session-175.md).


## Session 176 — revision validation paths

The scene tests now submit the revision form without evidence and with empty revised-model fields; both invalid submissions must keep the revision stage open and append no event. Separate skip fixtures assert that skipping produces no `belief_revised` event and that the exported skipped trace reloads with exact ordered event equality. Test SHA: `54e12d50094caafbc3f611c9215445d1b48624b0`. Run #487 (ID `51927798636`) verifies the exact test SHA; all 8 steps succeeded; decoded Godot 4.4.1 log 94,173 characters; **793 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51927798636. Later documentation commits are not covered. See [Session 176 Devlog](../../devlog/2026-12-26-session-176.md).

Run #488 verifies this prototype README descendant SHA `7ebaf8dc4116a115eeb9f76040cec774beb3e74d`; 8/8 steps succeeded; **793 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51927858618. It does not cover later documentation commits.


## Session 177 — Frozen Forecast shown during revision

The optional belief-revision screen now shows the original Commitment and a separate read-only five-target Forecast summary sourced from the canonical `forecast_committed` event. A regression assertion checks all five displayed categories against that event. The original Commitment and Forecast remain immutable after revision. Test SHA `4a5df866c7dc811e1e5f4a57e261fe020a84f1e3`; Run #492 verifies it: all 8 steps succeeded, Godot 4.4.1, **800 passed / 0 failed**. https://github.com/airanpaku-commits/main/actions/runs/51934448188. Run #491 for runtime SHA `ad8fa35615aae9f5f612e98830d700ead1f0e7db` was still running at the time of this note. See [Session 177 Devlog](../../devlog/2026-12-26-session-177.md).


### Runtime commit CI confirmation — Run #491
- Run #491 (ID `51934437490`) verifies exact runtime commit `ad8fa35615aae9f5f612e98830d700ead1f0e7db`; job `160570646350`; all 8 steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job.
- Decoded Godot 4.4.1 log: 94,173 characters; **793 passed / 0 failed**. The only occurrences of `SCRIPT ERROR:` and `ERROR: Failed to load script` are in the CI grep command itself, not Godot diagnostics. Two malformed-JSON negative-fixture parser errors are expected; Node.js 20 deprecation warning is non-fatal.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51934437490.
- Run #491 verifies the runtime-only SHA. Run #492 separately verifies the test SHA `4a5df866c7dc811e1e5f4a57e261fe020a84f1e3` with **800 passed / 0 failed**.


### Documentation CI confirmation — Runs #493 and #494
- Run #493 (ID `51934546009`) verifies prototype README SHA `ef8db1834dc38971542cc65da780772bc643178e`; job `160571001919`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,860 chars; **800 passed / 0 failed**. No actual GDScript error. URL: https://github.com/airanpaku-commits/main/actions/runs/51934546009.
- Run #494 (ID `51934577204`) verifies prototype README descendant SHA `5da9321be2e8fbd6ffd5ef70eab84882b880ecea`; job `160571106990`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,869 chars; **800 passed / 0 failed**. No actual GDScript error; two malformed-JSON negative-fixture parser errors are expected; Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51934577204.
- Run #494 does not verify the later root README commit. Exact push lookup for current root README HEAD should be checked separately.


### Evidence-list keyboard and scrolling affordances; Run #495–#497
The evidence list is now explicitly placed in a vertical `ScrollContainer` using automatic vertical scrolling, and each evidence `CheckBox` explicitly uses `Control.FOCUS_ALL`. The full-scene test asserts the scroll container mode and keyboard focusability of every offered evidence control. This verifies the control properties, not human usability or screen-reader behavior.

- Run #495 (ID `51934653908`) verifies prototype README SHA `860b49c34534cd2d32a8f80b00548e32eaae5767`; job `160571349477`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,869 chars; **800 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/51934653908.
- Run #496 (ID `51934723374`) verifies runtime SHA `9d49a1afa3ca7429720cedfe55ddc60a8d98cc4f`; job `160571570956`; all 8 steps succeeded; decoded Godot 4.4.1 log 94,795 chars; **800 passed / 0 failed**; no actual GDScript error. URL: https://github.com/airanpaku-commits/main/actions/runs/51934723374.
- Run #497 (ID `51934731382`) verifies exact accessibility test SHA `89e69a6b0ac9efa8e73252b12ce88ce2c833b95f`; job `160571597201`; all 8 steps succeeded; decoded Godot 4.4.1 log 95,466 chars; **807 passed / 0 failed**; no actual GDScript error. URL: https://github.com/airanpaku-commits/main/actions/runs/51934731382.
- The standard checkout Node.js 20 deprecation warning remains non-fatal. No 4.8 migration test was run; CI baseline remains 4.4.1.


## Session 178 — Godot 4.8 compatibility matrix (2026-12-26)

### Research question and hypothesis
Can the current Experiment 001 project import, launch and pass the same domain/integration suite on the supported Godot 4.8 stable release while retaining the pinned 4.4.1 baseline? Hypothesis: the current GDScript project is compatible with both versions; verify rather than infer from minor-version compatibility policy.

### Verified public facts
- Godot's official archive lists 4.8-stable released 2026-12-10 and 4.9-dev1 dated 2026-12-23: https://godotengine.org/download/archive/.
- The official release policy currently marks 4.8 and 4.7 supported, 4.6 partial, and 4.5/4.4 EOL: https://docs.godotengine.org/en/stable/about/release_policy.html.
- chickensoft-games/setup-godot@v2 parses strict semantic versions requiring major.minor.patch; source: https://github.com/chickensoft-games/setup-godot/blob/v2/src/utils.ts. The stable 4.8 release must be requested as 4.8.0, which the action maps to the 4.8 stable download.

### Alternatives and decision
- Keep 4.4.1 only: rejected as the sole verification baseline because Godot 4.4 is EOL.
- Replace 4.4.1 immediately with 4.8: rejected because migration should not remove a known baseline before cross-version evidence.
- Run a two-version matrix: selected. Both versions run the same import, smoke and domain/integration commands independently, with fail-fast disabled so one result does not hide the other.

### Exact changes
- Commit 772501d initially added a matrix with versions 4.4.1 and 4.8. Run #499 exposed that setup-godot@v2 rejects the shorthand 4.8 before engine installation.
- Commit 5798469 corrected the matrix value to 4.8.0; no prototype Runtime or test source changed.

### Actual CI evidence
- Run #499, ID 51941152959, exact SHA 772501d250b0404bc10f3a8a0aca5a7869aac170: Godot 4.8 job failed at Install Godot with Invalid version: 4.8; all subsequent steps skipped. The separate 4.4.1 job completed all 8 steps and its decoded 95,407-character log reports 807 passed / 0 failed. This was a CI configuration failure, not a project compatibility failure. Run: https://github.com/airanpaku-commits/main/actions/runs/51941152959.
- Run #500, ID 51941198764, exact SHA 57984691e8bd1578a071f57bc6e5f2b780add8b6: both matrix jobs completed all 8 steps successfully. Godot 4.8.0 job ID 160591945263, decoded log 95,165 chars, 807 passed / 0 failed. Godot 4.4.1 job ID 160591945576, decoded log 95,407 chars, 807 passed / 0 failed. Both jobs passed Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Neither decoded log contains an actual GDScript script-error or failed-script-load diagnostic. Run: https://github.com/airanpaku-commits/main/actions/runs/51941198764.

### Findings and limitations
- The current project imports, starts the main scene and passes all 807 automated tests under both Godot 4.4.1 and Godot 4.8.0 in this CI environment.
- This is automated Linux headless compatibility evidence, not proof of desktop/mobile rendering, input behavior, export templates, plugins, or human-facing UI parity on every platform.
- Keep 4.4.1 as the explicit legacy baseline for now; 4.8.0 is now the supported stable validation target. A later migration can remove 4.4.1 only after broader platform validation.
- Keyboard focus order, screen-reader behavior, small-window layout, long evidence-list usability and human pilot remain untested.
- No paid AI API, external cost, public issue/PR/discussion/comment/reply/reaction, or external publication was used.

### Next step
Add deterministic assertions for focus traversal and panel behavior at constrained viewport sizes where the scene test can verify actual Control geometry and focus transitions. Then conduct manual accessibility/usability review and plan a consented pilot; automated focus properties must not be presented as accessibility compliance.


### Session 179 — keyboard focus and constrained viewport
- Belief-revision evidence choices, three text fields, submit and skip now have an explicit cyclic next/previous focus graph.
- The revision panel is centered and bounded by the current viewport, with maximum dimensions 850x490; its scroll area follows the available panel size and the layout is recomputed on viewport size changes.
- Tests cover focus-neighbor NodePath resolution and geometry at 320x240, 640x480, 1024x768, 1920x1080 and zero-size. The live integration test checks applied panel geometry.
- Run #504 exact tested SHA `c842f09e5a4d6e66f80223cd8c5b2a8f95190e72`: Godot 4.4.1 and 4.8.0 each completed all 8 CI steps and reported 851 passed / 0 failed. https://github.com/airanpaku-commits/main/actions/runs/51947512537
- Runs #502 and #503 failed because of a stale `panel` identifier after refactoring; this was corrected in #504. These failures were real GDScript parse errors, not expected negative fixtures.
- Automated tests do not prove actual keyboard dispatch, screen-reader behavior, no clipping, or accessibility compliance. No human usability test was performed.
- Next: add reliable Tab/Shift+Tab and live resize tests, inspect small-window overflow, then conduct manual desktop/mobile review.


### Session 180 validation
The live revision UI now reapplies viewport-derived sizing after the ScrollContainer exists. A scene-level test resizes the active Viewport to 320x240 and asserts the ScrollContainer minimum follows the panel's available area, then restores the original size. Exact test SHA a5534cbf3cebb866af6a981ab66d4967dce5cde4 passed 853/0 on Godot 4.4.1 and 4.8.0 in Run #507. Manual rendering, child overflow, touch behavior, screen readers, and human usability remain unverified. See devlog/2026-12-26-session-180.md.


### Session 181 — keyboard dispatch regression
The full Main-to-export scene test now sends actual synthetic Tab and Shift+Tab key events through Input.parse_input_event while the belief-revision screen is active. It verifies GUI focus moves from the first evidence control to the next control and back. Run #509 tested exact SHA e72f71b9ec159c044b3fc2f2a626c16d648676ca; all 8 steps succeeded on both Godot 4.4.1 and 4.8.0, with 856 passed / 0 failed in each decoded log. This is headless event-dispatch evidence only; manual OS, screen-reader and device testing remain outstanding. See devlog/2026-12-26-session-181.md.


### Documentation follow-up — Run #510
Run #510 (ID 51961021102) verifies Prototype README SHA bbfe22a1aef034f54dbb71fe1fc5b333b26e3d48. Both matrix jobs completed all 8 steps. Godot 4.8.0 job 160654075275 decoded log 99,505 characters; Godot 4.4.1 job 160654075489 decoded log 100,221 characters; both report 856 passed / 0 failed. No actual GDScript script-error or failed-script-load diagnostic. Two malformed-JSON negative-fixture parser errors are expected; checkout Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51961021102. This run verifies the Prototype README SHA, not later Root README updates.


### Session 182 — repeated live viewport resize

The full Main-to-export scene test now resizes the active revision UI through 320x240, 640x480, 1024x768 and 1920x1080, checking panel position/size, scroll minimum size and scroll global-bounds containment after each change, then checking restoration. Run #512 (ID 51967942248) verifies exact test SHA 9d18774af1691cada9dd638df68b72f036699410. Both Godot 4.4.1 and 4.8.0 completed all 8 steps with 871 passed / 0 failed. This does not prove visual readability, screen-reader support or human usability. See [Session 182 Devlog](../../devlog/2026-12-27-session-182.md).

### Verified CI follow-up — Run #512
Run #512 (ID 51967942248) verifies exact test SHA 9d18774af1691cada9dd638df68b72f036699410. Both jobs completed all 8 steps: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Godot 4.8.0 job 160675965898: decoded log 100,972 characters, 871 passed / 0 failed. Godot 4.4.1 job 160675966150: decoded log 101,681 characters, 871 passed / 0 failed. No actual GDScript script error or failed-script-load diagnostic. Two malformed-JSON negative-fixture parser errors are expected; actions/checkout@v4 Node.js 20 deprecation warning is non-fatal. URL: https://github.com/airanpaku-commits/main/actions/runs/51967942248. This run verifies the test commit, not the later documentation commits.


## Session 183 — export readiness audit

The current main tree has no `export_presets.cfg`; `project.godot` declares no deployment target. The current CI workflow is headless-only (import, main-scene smoke test, domain/integration tests) and does not install export templates or execute an export. No speculative platform preset was added.

Run #514 (ID `51968127822`) verifies exact current main SHA `460023fddf0131598f04277b19984999efae03f7`. Godot 4.8.0 job `160676565843` and Godot 4.4.1 job `160676566177` each completed all 8 steps and report 871 passed / 0 failed. Decoded logs: 100,978 and 101,682 characters. The literal script-error patterns appear only in the workflow grep command, not as runtime diagnostics. Two malformed-JSON negative-fixture diagnostics are expected; checkout Node.js 20 deprecation warning is non-fatal. https://github.com/airanpaku-commits/main/actions/runs/51968127822.

Select one pilot deployment target before adding an export preset. After selection, validate export-template build, launch, trace save/reload/delete, cancellation, overwrite and write failure on that target. Headless CI does not establish export, renderer, OS input, storage permission or device parity.


### Verified CI follow-up — Run #515

Run #515 (ID `51982262780`) verifies exact prototype README audit commit `b072d0e9b03704b44923d61c328fe370ef71c44b`. Both jobs completed all 8 steps. Godot 4.4.1 job `160721216522`: decoded log 101,681 characters, 871 passed / 0 failed. Godot 4.8.0 job `160721216919`: decoded log 101,042 characters, 871 passed / 0 failed. No actual GDScript runtime diagnostic; script-error pattern strings appear only in the workflow grep command. Two malformed-JSON negative-fixture diagnostics are expected; checkout Node.js 20 deprecation warning is non-fatal. https://github.com/airanpaku-commits/main/actions/runs/51982262780. This verifies the prototype README commit, not subsequent devlog-only HEAD.


## Session 184 — pilot deployment decision (2026-12-27)

No deployment target is selected yet. Do not add a speculative export preset.

- **Web:** Godot 4.8 stores `user://` in an IndexedDB-backed virtual filesystem. Persistence depends on browser storage settings; private browsing can prevent it, and embedded iframes may require third-party cookies. `OS.is_userfs_persistent()` can help but may produce false positives. See https://docs.godotengine.org/en/4.8/tutorials/io/data_paths.html and https://docs.godotengine.org/ja/4.x/tutorials/export/exporting_for_web.html.
- **Native desktop:** `user://` resolves to the OS application-data directory and is writable in exported projects. Installation and OS-specific packaging still need validation. See https://docs.godotengine.org/en/4.8/tutorials/io/data_paths.html.
- **Mobile native:** app-private storage and device-specific lifecycle/export/delete behavior require a defined mobile cohort before implementation.

Select one target from actual participant access, installation tolerance and trace-retention requirements. Then implement one target-specific preset/adapter and verify export launch, cancel, overwrite, write failure, save, reload and deletion. No browser or desktop export has been built in this session.

### Session 184 verification boundary
- Starting main HEAD `347aab2681b3c4e7a67e911ebbf14a72825dc705` is a devlog-only commit; exact push-scoped workflow lookup returned no runs.
- Repository-wide Actions enumeration returned 516 total runs; #516 is latest.
- Run #516 (ID `51982379421`) verifies Prototype README SHA `6f969b3a163c5a8540989d5d4fdb18f8394329df`. Godot 4.4.1 job `160721591426` (101,682-character decoded log) and Godot 4.8.0 job `160721591631` (100,972-character decoded log) each completed all 8 steps and report 871 passed / 0 failed. Two malformed-JSON parser errors are expected negative fixtures; Node.js 20 deprecation warning is non-fatal. https://github.com/airanpaku-commits/main/actions/runs/51982379421.
- No new tests were run. The new platform comparison is documentation only; it does not validate export, IndexedDB persistence, native file permissions or human usability.
- Session 184 devlog: https://github.com/airanpaku-commits/main/blob/main/devlog/2026-12-27-session-184.md.
- Pilot deployment comparison: https://github.com/airanpaku-commits/main/blob/main/experiments/exp-001/human-transfer-pilot-technical-design.md.


### Session 184 CI confirmation — Run #517
Run #517 (ID `51990458461`) verifies exact Prototype README SHA `51a5e31b1ef8b4140e57824ea129cc2f37c6fb84`. Both Godot matrix jobs completed all 8 steps. Godot 4.4.1 job `160747239830`: decoded log 101,683 characters, 871 passed / 0 failed. Godot 4.8.0 job `160747240199`: decoded log 101,123 characters, 871 passed / 0 failed. No actual GDScript error; two malformed-JSON negative-fixture parser errors are expected; Node.js 20 deprecation warning is non-fatal. https://github.com/airanpaku-commits/main/actions/runs/51990458461. This does not validate an export or platform-specific persistence.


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


### CI verification — Run #522 (current main SHA)
Run #522 (ID `51990959153`) verifies exact main commit `8dab1a2bf8babf29fa163f124feb25bbfd91570c` via exact push-scoped lookup.
- Godot 4.8.0 job `160748832184`: all 8 steps succeeded; decoded log 101,051 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160748832500`: all 8 steps succeeded; decoded log 101,682 characters; **871 passed / 0 failed**.
- Both logs explicitly pass the staged trace replacement failure checks: failed replacement is reported, the previous valid trace is preserved, and temporary files are cleaned after successful recovery.
- Two malformed-JSON negative-fixture parser diagnostics are expected; actions/checkout@v4 emits a non-fatal Node.js 20 deprecation warning. No actual GDScript script-error/failed-script-load diagnostic.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51990959153.
- Scope: headless import/smoke/domain validation only. This does not establish crash/power-loss durability, browser IndexedDB persistence, native export permissions or participant usability.


### CI verification — Run #523
Run #523 (ID `51996718268`) verifies exact Prototype README commit `393ffbd06476dabc18a38b50a77f4ec27bc5451f` via repository-wide enumeration and exact commit-scoped push lookup.
- Godot 4.8.0 job `160767183071`: all 8 steps succeeded; decoded log 101,051 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160767183440`: all 8 steps succeeded; decoded log 101,681 characters; **871 passed / 0 failed**.
- Both logs explicitly pass staged replacement failure, preservation of the previous valid trace, temporary-file cleanup, reported write failure, and preservation of the previous trace after write failure.
- Source inspection confirms these failure cases use MemoryTraceFileSystem, not the OS/browser filesystem. The in-memory test also covers explicit save/export/delete consent, evaluator-only fixture exclusion, final/tmp/backup deletion and verification, idempotent deletion, and surfaced delete failure.
- Two malformed-JSON negative-fixture parser diagnostics are expected; actions/checkout@v4 Node.js 20 deprecation warning is non-fatal. No actual GDScript script-error/failed-script-load diagnostic.
- URL: https://github.com/airanpaku-commits/main/actions/runs/51996718268.
- This is headless validation only; it does not establish real platform persistence, crash durability, export permissions or participant usability.

## Session 189 — Godot 4.8 Web export deployment note (2026-12-27)

Godot 4.8's official Web export documentation says single-threaded export is preferred and the default since Godot 4.3. It avoids the cross-origin-isolation headers required by threaded Web export, but gives up engine threading and can have lower performance. Thread support and GDExtension support require cross-origin isolation; threaded hosting requires COOP/COEP headers. Source: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html.

This reduces one hosting obstacle for a possible browser pilot, but does **not** resolve the deployment decision:
- Web user:// persistence still depends on IndexedDB/browser storage. Private mode may prevent persistence; iframe use may require third-party cookies; OS.is_userfs_persistent() can produce false positives.
- Inactive browser tabs pause game processing. PWA cached assets may be evicted and are not a durable trace store.
- Default Web audio uses Sample playback and does not support audio effects; verify this only if audio becomes part of the pilot.
- Native desktop still offers conventional OS application-data storage but requires installation and packaging validation.

**Decision:** no target selected. If participant requirements later justify Web, start with single-threaded export and test actual performance, browser storage, trace download/export/delete, private mode, iframe and inactive-tab behavior. Do not enable threads or treat PWA cache as durable participant data without evidence.

At the pre-documentation main SHA be3b09adc37c15d15a48ebb9c216c3dd600f658c, Run #524 (https://github.com/airanpaku-commits/main/actions/runs/51996844252) was verified: Godot 4.4.1 and 4.8.0 each completed 8/8 steps and reported 871 passed / 0 failed. This is headless import/smoke/domain evidence only; it does not validate Web export or browser persistence. No runtime, schema, test, preset, or CI workflow changed in Session 189.


## Session 190 — Godot 4.8 browser eligibility and resource baseline (2026-12-27)

### Research question
Do Godot 4.8's official system requirements justify excluding Safari/WebKit from a browser pilot, and what minimum device resources should be considered when defining participant eligibility?

### Hypothesis
Safari/WebKit should not be blanket-excluded because the official exported-project system requirements list recent Safari/WebKit browsers. However, the Web export guide separately warns of Safari WebGL 2.0 issues and recommends Chromium or Firefox where possible. Treat Safari as supported in the broad baseline but higher-risk for project-specific validation, not as equivalent to Chromium/Firefox. Use the documented RAM/storage figures only as screening baselines for simple exported projects, not performance guarantees.

### Verified facts and sources
- Godot 4.8 system requirements list recent Firefox/ESR, Chrome/Chromium, Safari/WebKit browsers for Web exports. For a simple exported project, the stated minimum is 4 GB RAM on desktop/laptop and 2 GB RAM on mobile, with 150 MB storage. Recommended figures are 8 GB RAM on desktop/laptop and 4 GB on mobile, with 150 MB storage. The document explicitly warns that real requirements vary with project scope, renderer, resolution, graphics settings and other running applications; low-end hardware must be tested: https://docs.godotengine.org/en/4.8/about/system_requirements.html.
- The Godot 4.8 Web export guide says Godot 4 supports WebGL 2.0 through the Compatibility renderer only; Forward+/Mobile are not supported. It notes Safari has several WebGL 2.0 issues not shared by other browsers and recommends Chromium-based browsers or Firefox if possible: https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_web.html.
- These statements are not a simple contradiction: the system-requirements page provides a broad browser baseline, while the export guide identifies browser-specific risk. A pilot should record exact browser/OS versions and validate Safari separately rather than assume universal compatibility or exclude it without participant evidence.
- The 2 GB mobile / 4 GB desktop RAM values are for exported projects, not the Godot Web editor. Do not confuse them with the editor's higher memory requirements.

### Alternatives and rationale
- Exclude Safari/WebKit: simplifies initial test matrix but may unnecessarily exclude participants and conflicts with the broad official browser baseline.
- Treat all listed browsers as equivalent: overstates compatibility and ignores the documented Safari WebGL caveat.
- Chosen: retain Safari/WebKit as a candidate with an explicit compatibility risk; prioritize Chromium/Firefox for first smoke testing if Web is selected, then test Safari on representative devices. Use RAM/storage figures as provisional screening criteria only.

### Exact changes and evidence
- Documentation-only addition to this README. No runtime, schema, tests, export preset, or CI workflow changes.
- This note records public documentation facts; no exported build, browser test, performance measurement, IndexedDB persistence test, or participant study was run.
- Existing verified CI baseline before this documentation change: Run #525 (ID 52051064348), README commit efac05a650ebed806025fe9c0c62b3ad9ac85ecf; Godot 4.4.1 and 4.8.0 each completed 8/8 steps and reported 871 passed / 0 failed. This baseline does not validate the new browser eligibility claims in a running export.

### Unresolved questions and next step
- Actual participant device/browser distribution, recruitment channel, install tolerance and trace-retention requirements remain unknown; deployment target stays unselected.
- If Web is selected, test Chromium/Firefox first and Safari/WebKit separately; record exact browser and OS versions, device RAM, load/start success, input/resize behavior, IndexedDB save/reload/delete, private mode, iframe, inactive-tab resume and performance.
- Do not claim the stated minimum resource figures guarantee this prototype's performance. Test representative low-end hardware before finalizing eligibility.


### Run #526 — browser eligibility documentation CI result
The exact README commit `1f21228d59ff96c17eec4e6b42563852f47440ae` triggered Run #526 (ID `52063030111`); repository-wide Actions enumeration reached 526 total runs and exact commit-scoped push lookup returned #526 after completion.
- Godot 4.8.0 job `160980259352`: all 8 steps succeeded; decoded log 100,972 characters; **871 passed / 0 failed**.
- Godot 4.4.1 job `160980259640`: all 8 steps succeeded; decoded log 101,683 characters; **871 passed / 0 failed**.
- Both logs contain two expected malformed-JSON negative-fixture parser diagnostics and a non-fatal actions/checkout@v4 Node.js 20 deprecation warning. No actual GDScript runtime error; matching SCRIPT ERROR strings occur only in the workflow grep guard.
- Run URL: https://github.com/airanpaku-commits/main/actions/runs/52063030111.
- This validates the README documentation commit through headless import, main-scene smoke and domain tests only. It does not validate Web export, browser/WebGL compatibility, Safari behavior, IndexedDB persistence, performance or participant usability. No runtime, schema, test, export preset or workflow code changed.


## Godot 4.9-dev1 watch item — rendering thread default

**Checked:** 2026-12-27 15:23 JST. The official 4.9-dev1 snapshot (2026-12-23) enables the separate rendering thread by default for newly created projects. The release note says existing projects are not changed automatically; it can be enabled manually. The stated potential benefit is overlapping rendering with other frame work for CPU-bound games. The same release note identifies known issues tracked as GH-126031 and warns that frame instability or freezes may occur while these issues are addressed: https://godotengine.org/article/dev-snapshot-godot-4-9-dev-1/.

This project currently targets the Godot 4.8-era configuration and explicitly selects GL Compatibility. Do not enable the setting pre-emptively and do not move the CI matrix to a development snapshot. If/when a stable 4.9 migration is considered, compare the default and separate-thread modes on representative hardware, measure frame-time distribution and input responsiveness, and inspect freeze/regression behavior. Headless import/domain CI alone cannot establish rendering-thread stability or visual smoothness.

**Research question:** does separate rendering-thread scheduling improve the participant-facing spatial interaction at a measurable cost/risk? **Hypothesis:** any benefit is most likely on CPU-bound devices; no benefit is assumed for this mostly 2D/Control prototype. **Alternatives:** keep default threading; opt in only after measured improvement; defer migration until 4.9 stable. **Decision:** defer; retain current project settings and 4.4.1/4.8.0 CI. No runtime, project setting, tests, export preset or workflow changes were made. No 4.9 build was run. Unresolved: actual low-end device frame times, stalls, input latency and visual regressions. Next: only after a stable-version migration is justified, benchmark both modes on representative devices.
