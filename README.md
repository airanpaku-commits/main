# Experiment 001 — Godot Prototype

## 実行方法
1. Godot 4.4.1以降でこのディレクトリをImportする。
2. プロジェクトを実行する。

## 試せる操作
- 水を金属板にかける
- 電池を金属板につなぐ
- ロープを木材に結ぶ

## 実装範囲と制約
- オブジェクト状態の保持
- 操作入力と結果表示
- バージョン付き状態変更提案プロトコル
- 提案構造・対象参照・重複変更・古いrevisionの検証
- 型・値域・変更可能プロパティの検証
- 一括検証後の原子的な状態適用
- revisionと操作履歴
- ローカルデモ解釈器

**AI APIは未接続。** 相互作用の結果はMockInteractionResolverに記述したデモルールで決まる。現段階はAIによる未定義相互作用の検証前に、解釈器とゲーム状態管理の境界を検証するためのもの。

## 提案プロトコル
InteractionResolverは次の形式を返す。schema_versionは形式の互換性、base_revisionは提案が参照した世界状態のrevisionを表す。

    {
      "schema_version": 1,
      "base_revision": 0,
      "action": "水を金属板にかける",
      "explanation": "水が金属板にかかり、金属板が濡れた。",
      "changes": [
        {"object_id": "water", "property": "amount", "value": 2},
        {"object_id": "metal_plate", "property": "wet", "value": true}
      ]
    }

- InteractionProposal：必須フィールド、未知フィールド、型、対象参照、重複変更、revisionの整合性を検証する。
- WorldState：プロパティ固有の型・値域を検証し、全変更を検証してから一括適用する。
- base_revisionが現在の世界と異なる提案は拒否する。古い提案の再適用による二重消費を防ぐ。
- changesが空の提案は有効なno-opとして扱い、操作履歴には残すが世界revisionは進めない。

## 自動テスト
GitHub ActionsでGodot 4.4.1のheadless実行を行う。テストは提案形式、原子的適用、資源消費、履歴、古い提案の拒否、同一入力に対する決定論的テストダブルの再現性を確認する。

## AI接続について
AIは将来InteractionResolverの実装として接続する。AIは提案を返すだけで、ゲーム状態の正本を直接変更しない。APIキーはソースコードに含めない。


## Replayable vibration experiment adapter

`VibrationExperiment.perform_strike()` accepts a strike source, amplitude, frequency and observation threshold; it calls the deterministic `VibrationModel`, then emits an ordered two-event trace (action followed by qualitative observations). The trace includes the underlying model result for experiment inspection. This adapter is not connected to `main.tscn`, has no audio/visual feedback, and does not persist traces to disk. Qualitative intensity thresholds are authored instrumentation, not discovered physical laws.


## Playable vibration experiment controls (2026-12-19)

The main scene now contains a small player-facing vibration panel. Press **金属片を叩く** to perform a strike through `VibrationExperiment.perform_strike()`. Change the input frequency (0.5–4.0 in the model's frequency units) and compare the qualitative responses of the metal source, connected cable, hanging weight, and disconnected wooden panel.

The UI intentionally displays qualitative categories rather than received amplitudes. Each strike appends its action/observation trace to an in-memory session list. **The list is not persisted to disk and there is no replay control yet.** The underlying model result remains available to the adapter for evaluator-side inspection.

This is a first playable input path, not a human-tested discovery experience. The current graph, object properties, coupling, source, strike amplitude and observation threshold are authored constants. The frequency control varies one input, but the player cannot yet alter connections or object properties. The Godot smoke test verifies scene startup only; it does not verify visual layout, interaction quality, audio, or player understanding.


## Prediction and topology intervention (2026-12-19)

The panel now collects qualitative forecasts for the cable, hanging weight and isolated panel before a strike. It compares these forecasts with the observed categories and records forecasts, comparison rows and the topology state in the session trace. A single cable-to-weight edge can be toggled and reset to baseline.

This measures forecast agreement only. It does not establish causal understanding: a player can guess or memorize the one known graph, and the absent-node-as-no-response convention is an evaluator choice. The edge toggle is a constrained authored intervention, not free construction. A hold-out topology and human playtest are still required.


## Capability audit (2026-12-19)

The current action vocabulary was audited against multiple candidate goals. The one cable-to-weight toggle supports only the same binary path and its inverse; arbitrary target selection and reusable multi-path construction are unavailable. No source code changed in this audit. See [current capability audit](../../experiments/exp-001/current-capability-audit.md). The prototype remains a constrained signal puzzle substrate, not evidence of player-authored affordance expansion.


## Proposed generic topology operation (2026-12-20)

The next candidate is specified in [generic topology operation specification](../../experiments/exp-001/generic-topology-operation-spec.md). The current prototype still has only its authored edge toggle. Generic connect/disconnect, stable edge IDs, capacity validation, and the two-goal capability tests are not implemented.

## Generic topology graph (2026-12-20)

`scripts/topology_graph.gd` now provides a generic directed graph API for compatible nodes. It supports `connect_nodes(source, target)` and `disconnect_edge(edge_id)`, with stable graph-owned edge IDs, uniform incoming/outgoing capacity 2, exact port-type compatibility, and atomic rejection of invalid operations. The coupling used by the vibration model remains internal and fixed; topology operations cannot tune physical response parameters.

Automated tests now exercise two distinct graph structures against the same vibration propagation model, plus invalid operations, negative controls and prerequisite-removal counterfactuals. The graph is not yet connected to player input or the main scene. [Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814) confirms the code/test commit completed successfully with 160 passed / 0 failed in the decoded log. Subsequent documentation-only commits were not covered.


## Diegetic topology interaction — design only (2026-12-20)

The next player-facing direction is a spatial cable-end attachment interaction, not a node/edge graph editor. A player would pick up a loose cable end and attach it to an in-world contact surface; the controller would translate that physical action into the existing generic `TopologyGraph` connect/disconnect API.

No such interaction is implemented. The current scene remains a Control-based panel with the authored cable/weight toggle; the generic graph is isolated and only used by scripted tests. The interaction proposal and its anti-recipe checks are documented in [diegetic topology interaction](../../experiments/exp-001/diegetic-topology-interaction.md).



## Physical cable reciprocity audit (2026-12-20)

Before connecting the diegetic cable-end interaction, a modeling mismatch was identified: the current topology graph and vibration propagation are directed, but the proposed cable has no modeled one-way mechanism. The current graph therefore represents directed signal routing, not an ordinary passive cable. See [reciprocity audit](../../experiments/exp-001/reciprocity-audit.md).

The player-facing cable interaction is blocked on a topology correction: one physical attachment should have one stable edge identity and allow propagation from either endpoint under the first passive-cable model. No runtime code or reverse-source test has been added yet.


## Passive physical topology correction (2026-12-20)

The isolated topology now represents one ordinary physical attachment as one undirected edge with endpoints `a` and `b`. Reversing endpoint order is a duplicate, not a second connection. Capacity is counted per physical endpoint. The vibration model traverses physical edges from either endpoint. Legacy `from/to` directed input remains supported for older routing fixtures only.

Reverse-source, duplicate endpoint-order, endpoint-capacity and disconnect-both-directions regression assertions have been added. Run #56 was in progress at the time of this update; no CI result is claimed yet. The graph remains disconnected from player input. No cable-end controller or human playtest is implemented.


### CI correction status
Run #56 failed (137 passed / 7 failed) due to the GDScript inferred-boolean parse error and an incorrect capacity-boundary assertion. Fixes are in `9fd703e` and `cb3dfd1`. Run #59 is queued; no successful result is claimed yet.

## Runtime topology integration — 2026-12-20

The Listening Span runtime now constructs its cable network through `TopologyGraph` rather than hard-coded directed `from/to` edge dictionaries. The metal–cable and cable–weight attachments are represented as undirected physical edges with graph-owned identities. The existing connect/disconnect UI action removes and recreates the cable–weight edge through the graph API, and `VibrationModel` receives the graph snapshot. This removes the previous mismatch where the game scene taught one-way transmission despite the physical cable design.

The scene-start test now exercises the actual main scene instance: it checks the two physical edges, verifies that the runtime edge data is undirected, toggles the cable off/on, and verifies that reconnection receives a fresh edge identity. This remains a button-driven prototype, not diegetic cable-end manipulation or a human-tested experience. The physical model is still a deterministic signal approximation, not a full mechanical solver.


### Coupling compatibility
The live scene passes the previous 0.8 coupling explicitly to `TopologyGraph.connect_nodes()`. The graph validates coupling in [0,1]; its default remains 1.0 for callers that do not specify a value. This avoids accidentally changing the Listening Span's prior attenuation while migrating from directed literals to physical graph edges.



### Runtime integration CI result — 2026-12-20
- Run #65, commit `d4a6a3b`, verified the scene integration with **173 passed / 0 failed** (Godot 4.4.1; all workflow steps succeeded).
- Run #69, commit `5a3e3ad`, verified explicit coupling compatibility and the scene assertion with **174 passed / 0 failed** (Godot 4.4.1; all workflow steps succeeded).
- Run #70 targets a later documentation commit and was still running at the latest check. Do not infer its outcome from #69.


## Runtime coupling regression (2026-12-20)

The initial physical edges used coupling 0.8, but reconnect and reset accidentally used the graph default 1.0. The scene now uses one named 0.8 constant for all creation paths. The main-scene test checks coupling after reconnect and after reset-to-baseline. Commits: `12c4bdf`, `5a74a52`. Runs #72 and #73 were in progress when this was recorded; no result is claimed yet. See [Session 30](../../devlog/2026-12-20-session-30.md).


### CI correction record — 2026-12-20
Runs #72 and #73 failed (**167 passed / 2 failed**) because the previous edit accidentally removed the opening brace from the `NODE_LABELS` dictionary in `main.gd`. This caused a script parse error and two downstream scene-test failures. Corrected in commit `d86e400`. Run #75 was still executing Domain Tests at the latest check; no success is claimed yet. Run #74 targets the preceding malformed revision.


### Coupling transition regression — verified (2026-12-20)
The initial edge coupling is 0.8 and is now preserved after reconnect and reset. The first edit had a missing opening brace in `NODE_LABELS`, so Runs #72–#74 failed with **167 passed / 2 failed** due to a GDScript parse error and two downstream scene assertions. Corrected in `d86e400`. Run #75 completed successfully with Godot 4.4.1 and **176 passed / 0 failed**; Checkout, Install Godot, Project Import, Main Scene Smoke Test and Domain Tests all succeeded. Run #76 is a later documentation run, queued at the latest check.


## Port identity audit (2026-12-20)

The current graph connects whole nodes, not individual ports. The planned spatial interaction selects a particular cable end, so a controller-side occupancy map would duplicate graph constraints. Port-level topology and cable-internal transmission must be specified before drag/drop implementation. See [Session 31](../../devlog/2026-12-20-session-31.md). No spatial interaction code or tests have been added.

## Port-level topology design gate (2026-12-20)

[Port-level topology contract](../../experiments/exp-001/port-level-topology-contract.md) separates component-owned ports, external attachments and internal component transfer. This resolves the identity mismatch between a physical cable end and the current whole-node graph API at the design level only. No port-level runtime API, projection adapter, spatial scene or controller has been implemented. The existing 176-test CI result is Run #77 for commit dfd62a4, not current HEAD. See [Session 32](../../devlog/2026-12-20-session-32.md).


## Port topology implementation spike (2026-12-20)

Added `scripts/port_topology_graph.gd` as an isolated model. Components own named ports and passive internal links; external attachments join exact ports and receive graph-owned connection IDs. Capacity is enforced per port, compatibility is symmetric exact-class equality, and rejected operations leave revision and next identity unchanged. `topology_projection()` emits stable port vertices and internal/external edges, but is not yet a physics-ready `VibrationModel` input: physical node parameters and a separately tested adapter are still required.

Regression assertions were added for port identity, independent ends, capacity, incompatibility, duplicate endpoint order, atomic rejection, detach/internal-link persistence and deep snapshots. They have not yet been confirmed in a completed Actions run. Run #82 targets an earlier source commit, so its result must not be used to claim these tests passed. See [Session 33](../../devlog/2026-12-20-session-33.md).


### CI failure diagnosis and correction — Session 33 (2026-12-20)
- Run #82 (ID 50565449515) failed: **193 passed / 2 failed**. Decoded log showed the projection-key assertion still expected delimiter-based IDs after the implementation changed to JSON-encoded component/port pairs; the detach test also expected 2 projected edges although the fixture correctly retained one internal link plus two external attachments after removing only the source attachment (3 edges total).
- Run #83 (ID 50565455303) included the collision-safe vertex-key expectation and failed **194 passed / 1 failed**. Its only remaining failure was the incorrect edge-count expectation.
- Corrected the assertion to 3 in commit `14d06a7`. Run #85 (ID 50565522797) was queued and then observed in progress at Verify project import; no result or count is claimed yet.
- The failures were test-expectation errors, not evidence that the graph operation itself failed. The corrected run must confirm this; inspect its job and decoded log before treating the spike as validated.


### Port topology CI correction — verified (2026-12-20)
- Run #85 (ID 50565522797), associated with test correction commit `14d06a7`, completed successfully. Job `test` and all steps (Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, cleanup) completed successfully.
- Decoded job log confirms Godot 4.4.1 and **195 passed / 0 failed**. The log contains the port-level regression suite and the corrected edge-count assertion. [Run #85](https://github.com/airanpaku-commits/main/actions/runs/50565522797).
- This verifies the port graph and tests as of `14d06a7`. Subsequent documentation-only commits are not covered by Run #85. No claim is made that the current documentation HEAD has a separate CI run.


## Port-to-vibration adapter spike (2026-12-20)

Added scripts/port_vibration_adapter.gd to convert PortTopologyGraph.topology_projection() into the explicit node/edge input expected by VibrationModel. Physical parameters are supplied separately and must cover every projected port; the adapter rejects missing or invalid records instead of assuming material values.

The new tests exercise source-to-receiver propagation through both ends of a cable and its internal link, reverse propagation, preserved 0.8 coupling, and independent detach counterfactuals. Commit 464cd6b contains the test addition; CI is pending verification. No player-facing scene or spatial interaction has been migrated.

## CI verification — 2026-12-20

- [GitHub Actions Run #89](https://github.com/airanpaku-commits/main/actions/runs/50570102154), for test commit 464cd6b9c5f9fba7f8bc2738973b61df67162983, completed successfully.
- Job test and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all completed successfully.
- Decoded job log confirms Godot 4.4.1 and **210 passed / 0 failed**. This includes the adapter integration/counterfactual tests.
- Run #90 for a later prototype README documentation commit was queued at the time of inspection; it is not needed to validate the adapter code and must not be described as complete.

Session 35 finite-input correction verified by [Run #94](https://github.com/airanpaku-commits/main/actions/runs/50575566815): Godot 4.4.1, **216 passed / 0 failed**, including NaN/infinity regressions. This covers code/test commit a5a48dd, not subsequent documentation commits. The current vibration equation remains a heuristic, not a calibrated SDOF response.

## Vibration model identifiability limitation (2026-12-20)

The deterministic model is a heuristic signal score, not a parameter-identifying physical solver. Distinct mass/stiffness and coupling/damping combinations can produce identical outputs; source-node physical parameters are not used for the first-hop response. A regression test for these invariances was added in `ed9a2c8`; CI is pending. See the [identifiability audit](../../experiments/exp-001/vibration-parameter-identifiability-audit.md). Do not interpret qualitative observations as unique material measurements.



## Parameter identifiability and next evaluation gate (2026-12-20)

The current vibration model does not support unique inference of all authored physical parameters. The regression suite for these equivalences is verified by [Run #97](https://github.com/airanpaku-commits/main/actions/runs/50581421603): Godot 4.4.1, **220 passed / 0 failed**, all workflow steps successful. Run #97 covers test commit `ed9a2c8`, not later documentation commits.

The next candidate is a replayable player-forecast trial: capture receiver-level qualitative probabilities and confidence before a strike, compare matched intervention outcomes, include a negative control and hold-out topology, and score forecasts separately from player-experience outcomes. This harness is not implemented; the existing model remains a deterministic heuristic, not a calibrated mechanical solver.


## Passive session event recorder (2026-12-20)

`scripts/session_event_recorder.gd` provides a scene-independent, append-only trace envelope with sequence validation, payload isolation, distinct action-attempt/action-resolution events, phase-gated forecasts, forecast-before-outcome validation, and JSON round-trip support. It is not yet connected to gameplay or disk persistence. Tests are in `tests/test_runner.gd`; the current implementation awaits CI verification. This instrumentation does not itself create a novel player experience.


## Session event recorder — CI verified (2026-12-20)

- [GitHub Actions Run #105](https://github.com/airanpaku-commits/main/actions/runs/50601762580), code/test commit `954a064f9673c7c650e419aeda7ba5eaaecc1f4f`, completed successfully.
- Job `test` and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all succeeded.
- Decoded job log confirms Godot 4.4.1 and **236 passed / 0 failed**, including session trace JSON round-trip and passive-recording non-mutation.
- This verifies the isolated recorder and test suite only. It is not connected to the scene and has no persistent storage, export/deletion or consent workflow.


## Session trace persistence gate (2026-12-20)

The recorder is verified as an in-memory component, not a persistence system. Before scene integration, implement a separate opt-in local store with staged save/validation, explicit export and deletion, injected failure tests, and strict evaluator-data exclusion. The design is in [Session Trace Storage Contract](../../experiments/exp-001/session-trace-storage-contract.md). No storage implementation, consent UI, export/delete flow or human study exists yet.

Run #106 verifies the previous documentation commit at 236 passed / 0 failed; it does not verify this new documentation commit or any storage behavior.


## Session 41 — local trace storage

Added scripts/session_trace_store.gd and scripts/local_trace_file_system.gd. Persistence is explicit and separate from event recording; staged JSON is restored into a fresh recorder before replacement. Failure-injection tests cover consent, round-trip, replacement recovery, write failure and path traversal. Run #110 (https://github.com/airanpaku-commits/main/actions/runs/50618887485): Godot 4.4.1, **246 passed / 0 failed**. No gameplay scene integration, export/delete UI or cross-platform crash-safety claim.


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


## Session 45 — Session 44 CI verification and consent-surface gate (2026-12-21)

### Question and decision
Does Session 44's trace export/deletion API now have direct CI evidence, and what is the next meaningful boundary? Run #114 verifies the implementation. The next step is a separate, explicit Trace Vault UI contract/prototype; do not attach persistence to ordinary gameplay or imply that export uploads data.

### Verified facts and sources
- Repository HEAD: `0533f137132d597b3b5dccec8152952e65a27c0e` (main); latest push 2026-12-20T14:25:18Z.
- [GitHub Actions Run #114](https://github.com/airanpaku-commits/main/actions/runs/50637191871), workflow `Godot headless tests`, completed success for the current HEAD. Job `test` and Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, cleanup all completed successfully.
- Decoded job log: Godot 4.4.1; `TEST SUMMARY: 263 passed, 0 failed`. The log contains 263 PASS lines and no FAIL lines. This run directly includes Session 44 export/delete tests.
- Repository is public, unarchived, default branch `main`, and `has_discussions=false`.
- Comment scan from checkpoint `2026-12-20T02:22:55Z`: open and closed issue searches returned zero; all-state PR search returned zero; issue-comment and inline-review-comment REST collections since the checkpoint both returned empty arrays. Discussions are disabled. No new external comments/reviews found; no replies or reactions made. New successful scan checkpoint: `2026-12-21T00:27:56+09:00`.
- GitHub Actions workflow-run/job-log API references: https://docs.github.com/en/rest/actions/workflow-runs and https://docs.github.com/en/rest/actions/workflow-jobs.

### Hypothesis and alternatives
Hypothesis: completing the data API is not sufficient for trustworthy participant use; the next risk is whether consent, destination, retention and deletion semantics are understandable before any trace is written or exported.
- Build platform-specific download/picker directly into SessionTraceStore: rejected; it would mix storage with platform UI.
- Auto-save or auto-export after gameplay: rejected; it contradicts explicit consent boundaries.
- Add AI analysis of traces: deferred; it adds no evidence of a novel player experience and increases data sensitivity.
- Selected: specify and implement a separate Trace Vault surface with distinct recording, local-save, export and delete actions; state explicitly that export returns a file payload for a user-selected destination and does not upload.

### Exact changes / experiment steps
- No runtime code changed in this verification session.
- Re-inspected current HEAD, latest Actions run, job step summaries and decoded job log.
- Audited SessionTraceStore and SessionRecordingSession boundaries against the run's tests.
- Updated the project status notes and this devlog with verified evidence and the next gate.

### Results, negative findings and limitations
- Run #114 verifies the API and tests, not a participant-facing consent UI or platform download flow.
- Export returns validated participant JSON; no browser download/desktop picker is invoked.
- Delete verifies absence of the known final, `.tmp` and `.bak` paths only; it is not secure erasure and cannot discover arbitrary orphan files.
- Recording consent, persistence consent, export consent and deletion consent still have no user-facing comprehension test.
- This is research infrastructure. No claim of novel player experience, player agency, or user benefit is supported yet.
- Workflow still pins Godot 4.4.1; this session does not change the engine version.

### Next step
Write a concise Trace Vault interaction contract covering independent consent, no-upload wording, destination selection, failure states, revocation/retention disclosure and confirmation before deletion. Then implement it as a standalone panel with tests; keep it outside the game-world simulation and run a human comprehension test only after explicit study approval.


## Session 46 — Trace Vault UI contract (2026-12-21)

Defined [Trace Vault UI Contract](../../experiments/exp-001/trace-vault-ui-contract.md): recording, local save, export and deletion remain independent actions with distinct confirmations and failure states. Export is explicitly no-upload and requires a platform destination adapter; retention is not promised until implemented; deletion is not secure erasure. This session adds no runtime UI or human-study evidence. See [Session 46 devlog](../../devlog/2026-12-21-session-46.md).


## Trace Vault implementation gate — Session 47 (2026-12-21)

The UI remains deferred because the current trace store can load only by a caller-supplied session ID and the filesystem adapter cannot enumerate directory entries. A participant-facing overview and record selection would therefore be incomplete. The next prerequisite is an injected, bounded directory listing plus strict filename and recorder-schema validation; only participant-safe summaries may be exposed. See [Trace Vault UI contract](../../experiments/exp-001/trace-vault-ui-contract.md) and [Session 47 devlog](../../devlog/2026-12-21-session-47.md). No runtime code changed in Session 47.


## Trace discovery API — Session 48

SessionTraceStore.list_traces() now enumerates direct-child JSON candidates through the injected filesystem adapter. It validates filenames, caps the directory at 500 file entries, limits each record to 1 MiB, and validates the complete recorder schema. Results are deterministic participant-safe summaries containing only session_id, phase, event_count, and duration_ms. Malformed, oversized and unreadable valid-name candidates are returned as diagnostics. Temporary/backup, nested and invalid-name entries are excluded.

The aggregate read budget is not yet capped (the theoretical per-call ceiling is about 500 MiB), and size-check/read races remain possible. This is not a security boundary. Trace Vault UI and platform destination adapters remain unimplemented. CI for Session 48 code is pending verification.


### Trace discovery CI verification (Session 48)
[Run #125](https://github.com/airanpaku-commits/main/actions/runs/50669649638) verifies commit c96b7a5: Godot 4.4.1, all workflow steps successful, 274 passed / 0 failed in decoded job log. Runs #121–#124 failed due to a test-script type-inference parse error; the test variable was explicitly typed and Run #125 passed. The UI, platform destination adapter and participant comprehension test remain unimplemented.


## Trace discovery aggregate byte budget — Session 49

Trace discovery now caps aggregate candidate bytes at 16 MiB. It returns an explicit error with byte-limit metadata instead of a partial overview when the next candidate exceeds the ceiling. The 500-entry and 1 MiB per-file limits remain. A regression test covers 17 one-MiB candidates. This is not a security boundary; size-check/read races remain possible. CI verification is pending in Runs #127/#128. No Trace Vault UI or gameplay integration is implied. See [Session 49](../../devlog/2026-12-21-session-49.md).


## Session 53 — Categorical forecast integration gate

The current scene asks for categorical predictions but stores them only in its local in-memory trace. SessionEventRecorder v1 requires a numeric probability for each forecast, so direct integration would require inventing probabilities. This is rejected. Before wiring the scene to the recorder, add a versioned, backward-compatible categorical forecast form and a distinct self-reported ordinal confidence field; retain probability forecasts only for explicitly probabilistic tasks. The model itself is a deterministic graph heuristic, not a calibrated physical wave solver. Run #130 remains in progress with unreadable decoded logs; no test result is claimed. See [Session 53](../../devlog/2026-12-21-session-53.md).


## Session 54 — Aggregate budget now preflights before reading

list_traces() first sums eligible candidate sizes and rejects aggregate overflow before opening or parsing any candidate. A regression assertion verifies zero reads on overflow. The test fixture uses a valid JSON string at the 1 MiB per-file ceiling rather than a 1 MiB malformed raw string, preventing parser diagnostics from flooding CI logs. The 16 MiB limit is now an actual pre-read budget for the enumerated file sizes; size-check/read TOCTOU remains. Code/test commits: 98df3da, 89bde2c; CI pending. Runs #130/#131 remained in progress with no terminal summary when inspected. Details: [Session 54](../../devlog/2026-12-21-session-54.md).


### Session 54 — verified aggregate-budget preflight

[Run #133](https://github.com/airanpaku-commits/main/actions/runs/50714255450) verifies commit 89bde2c: Godot 4.4.1, all workflow steps successful, 283 passed / 0 failed. The decoded log includes the assertion that aggregate overflow is rejected before any candidate file is read. Run #132 verifies code commit 98df3da at 282 passed / 0 failed. Run #134, triggered by this documentation update, is pending at the time of writing. Session 54 details and remaining TOCTOU limitation are in the [devlog](../../devlog/2026-12-21-session-54.md).


## Verification follow-up — 2026-12-21

Run #134 (prototype README commit 8fb2ffdc2dd26bc818d6b95057f28c1145499c82) subsequently completed successfully. Job test and all workflow steps succeeded; decoded job log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #134](https://github.com/airanpaku-commits/main/actions/runs/50714304868). Run #135, triggered by the CI-recording update in the prototype README (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06), is now the latest run and was still in progress at the time of this follow-up; its Install Godot step was in progress, so no result is claimed. The successful Run #133 remains the code/test evidence for the zero-read assertion.


## Verification follow-up 2 — 2026-12-21

Run #135 (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06) completed successfully after the previous note. Job test and all steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. The log contains one expected JSON parser diagnostic from the small malformed-record fixture; the test job still completed successfully and the summary is explicit. [Run #135](https://github.com/airanpaku-commits/main/actions/runs/50714403442). The latest repository-wide run is now #136 for commit 4f7ace82cb615b8747a045590a234c65874e9c56, currently queued; no result is claimed for #136. The directly relevant code/test evidence remains Run #133 (283/0, including zero-read assertion).


## Verification follow-up 3 — 2026-12-21

Run #136 (commit 4f7ace82cb615b8747a045590a234c65874e9c56) completed successfully. Job test and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #136](https://github.com/airanpaku-commits/main/actions/runs/50714454815). Run #137 for commit 9c3f6bb08ab3aea1164e5d263428772d26886ff0 is the latest run and was queued at the time of this note; no result is claimed. Runs #133–#136 each verify the code/test tree with 283 passed / 0 failed; Run #133 is the direct evidence for the new zero-read assertion.


## Session 55 — Forecast schema v2

SessionEventRecorder distinguishes probability from categorical forecasts. Categorical values are none, weak, medium and strong; optional confidence is a self-reported ordinal integer from 1 to 5, not a probability or calibration score. Schema-v1 traces load and migrate to explicit v2 probability records. The player-facing scene is not yet wired to this recorder; no participant study or transfer result is claimed. CI pending.


### Session 55 CI verification

Run #140 exposed a schema-version normalization defect (271 passed / 10 failed, with downstream trace-store failures). The focused loader correction is verified by [Run #142](https://github.com/airanpaku-commits/main/actions/runs/50721181909): Godot 4.4.1, all steps successful, **289 passed / 0 failed**. The recorder supports categorical and probability forecast forms with schema-v1 loading; the scene is not yet connected to the recorder.


## Session 56 — Forecast capture integration gate (2026-12-21)

The live panel collects categorical forecasts but does not yet use SessionEventRecorder. Schema v2 and the consent coordinator are available; the next implementation must connect them without converting categories to probabilities or assuming confidence. Recording must be off by default, forecast events must precede the strike outcome, and save/export/delete remain separate explicit actions. The integration contract and test plan are in [Session 56 devlog](../../devlog/2026-12-21-session-56.md). No runtime integration or human evaluation is claimed yet.


## Session 57 — Recorder integration gate recheck (2026-12-21)

Run #144 verifies the code/test tree at `0b6675a`: Godot 4.4.1, **289 passed / 0 failed**, confirmed in the decoded job log. It includes schema-v2 categorical forecast validation and the recording-consent lifecycle tests. The later documentation HEAD is not covered by that run. The live panel still does not expose recording consent/status and still retains forecasts only in scene-local memory. No runtime integration was added in Session 57. Next: add an explicit opt-in control and tested event adapter; do not save automatically. See [Session 57](../../devlog/2026-12-21-session-57.md) and [Run #144](https://github.com/airanpaku-commits/main/actions/runs/50727963988).


## Session 59 — Phase protocol review (2026-12-21)

The recorder cannot yet represent the intended unprompted-exploration → forecast-trial sequence: phase is fixed at recorder creation and forecast events are invalid in the initial phase. The current UI also displays forecast controls immediately, so attaching the recorder as-is would mislabel prompted behavior as spontaneous discovery. Next: add an explicit forward-only phase transition and hide forecast controls until the player deliberately enters the forecast trial. No runtime changes were made in Session 59. See [phase-transition design](../../experiments/exp-001/phase-transition-design.md) and [Session 59 devlog](../../devlog/2026-12-21-session-59.md).

### Session 61 — Recorder schema v3

`SessionEventRecorder` now supports explicit forward-only phase transitions and schema-v3 replay. Historical event phases are preserved; v1/v2 traces remain loadable and are re-emitted as v3. `SessionRecordingSession.transition_phase()` requires an active consented session. Regression tests cover transition order, failed-transition atomicity, phase-local forecast outcomes, mixed-phase round-trip, invalid envelope rejection and legacy compatibility. The UI still presents forecasts immediately and remains a known protocol mismatch.


## Session 62 — Unprompted-first exploration UI (2026-12-21)

The vibration panel now opens in an observation-first phase. Forecast selectors are hidden, and the player can strike the metal source and inspect qualitative responses without making predictions. The player explicitly enters Forecast Trial to reveal the selectors; strikes there require deliberate selections for every target and then show prediction comparison. Scene-local entries are tagged with their phase. This is not yet connected to consented participant recording, and Holdout Transfer is not yet presented in the UI. The small graph, material parameters and available intervention remain authored; this is not evidence of open-ended discovery or player understanding. See [Session 62 devlog](../../devlog/2026-12-21-session-62.md).


### Session 62 CI verification

Run #159 failed because the regression test called nonexistent `HBoxContainer.is_hidden()`; the decoded log contains a Godot SCRIPT ERROR. The test was corrected to use `visible`. [Run #160](https://github.com/airanpaku-commits/main/actions/runs/50780743938) confirms Godot 4.4.1, **312 passed / 0 failed**, and successful import, smoke test and domain test steps for code/test commit `40e6ed2`. This is not a human playtest.


## Session 63 — Affordance audit and next gate (2026-12-21)

The latest repository-wide Actions run is [#162](https://github.com/airanpaku-commits/main/actions/runs/50780926304), created 2026-12-21T10:31:01Z for `daa9fc3`. The single `test` job and all steps succeeded; decoded log confirms Godot 4.4.1 and **312 passed / 0 failed**. Current HEAD `06c0290` is a later README-only commit and is not directly covered.

A fresh read of `main.gd`, `topology_graph.gd`, `vibration_model.gd`, and `vibration_experiment.gd` confirms the player-facing affordance is still one strike source, frequency adjustment, and one cable/weight toggle. The graph enforces exact port-type equality and a maximum of two connections per node. The vibration model is a strongest-path signal heuristic with a simple detuning/damping response, not a time-domain or calibrated mechanical solver. Therefore a goal-selection UI at this point would add an abstract target to a mostly fixed affordance set. The next implementation gate is the documented minimal 2D room and generic cable-end interaction; keep the graph API authoritative and avoid target-name or goal-name special cases. No runtime changes or local tests were performed in Session 63.


### Session 63 CI verification

[Run #163](https://github.com/airanpaku-commits/main/actions/runs/50811440807) confirms documentation commit `7abe4056a5894e323cd4c6cf494cf3c6f9a29db5`: Godot 4.4.1, job `test` and all steps successful, **312 passed / 0 failed** in the decoded log. No runtime changes were included.


## Session 64 — Cable interaction boundary

The next spatial interaction must use `PortTopologyGraph`, not `TopologyGraph.connect_nodes`, as its source of truth. A cable has two component-owned endpoints plus an internal transfer link; player attachments connect exact ports and receive stable graph-owned connection IDs. The controller should only map hold/release/cancel/detach input to `attach_ports` and `detach_attachment`; compatibility, capacity and duplicate checks stay in the graph. No spatial controller or scene has been implemented yet. See [diegetic interaction design](../../experiments/exp-001/diegetic-topology-interaction.md) and [Session 64 devlog](../../devlog/2026-12-21-session-64.md).

Run #164 verifies current HEAD `dd52135` with Godot 4.4.1 and **312 passed / 0 failed**; all listed job steps succeeded. This is domain/regression coverage, not spatial-interaction or human-playtest evidence. [Run #164](https://github.com/airanpaku-commits/main/actions/runs/50811605189).


## Session 65 — Cable interaction controller (2026-12-21)

Implemented `CableInteractionController` as a thin input adapter over `PortTopologyGraph`. It stores an exact held component/port without changing topology; release delegates to `attach_ports`; cancel is non-mutating; detach delegates the exact graph-issued connection ID to `detach_attachment`. The graph remains the only authority for compatibility, capacity, duplicate prevention, identity and revision.

Added deterministic tests for hold/cancel non-mutation, valid release and single revision increment, incompatible release atomicity, recovery after rejection, a second independent attachment, exact-ID detach, preservation of internal continuity and unrelated attachments, deterministic snapshots, and unknown-ID rejection. This is controller-level engineering progress only: no spatial scene, pointer/touch wiring, player study or evidence of intuitive discovery exists yet.

CI caution: Run #166 verified the controller-file commit `72a96c0` at 312 passed / 0 failed, but ran before test-runner commit `d82e9da`; it does not verify the new controller tests. No result for the test-runner commit was available when Session 65 was recorded. Do not claim the new tests passed until a matching workflow log confirms them. See [Session 65 devlog](../../devlog/2026-12-21-session-65.md) for exact changes, evidence and limitations.


### Session 65 verified CI update

[Run #167](https://github.com/airanpaku-commits/main/actions/runs/50833726648) verifies controller/test commit `d82e9da7a5d05487449d8849844870161fa3c100`: all job steps succeeded; decoded Godot 4.4.1 log confirms **332 passed / 0 failed**, including the new cable interaction controller tests. The later documentation-only commits are not covered by this run. See `devlog/2026-12-21-session-65.md` for exact step results and limitations.


## Session 66 — Live-scene integration gap (2026-12-22)

The cable interaction controller and its tests are present, but the player-facing main scene does not use them. `scenes/main.tscn` remains a Control root; `scripts/main.gd` builds the existing panel UI, initializes the older `TopologyGraph`, and exposes a single cable/weight toggle. `CableInteractionController` operates on `PortTopologyGraph`. These are separate paths today. The prototype therefore does not yet offer spatial cable manipulation.

Do not bolt the controller onto the current toggle as a cosmetic replacement. The next implementation should make a minimal 2D room and use `PortTopologyGraph` as the single topology source for rendered component ports, cable internal continuity, external attachments and the vibration adapter projection. Keep the existing observation/forecast UI as temporary evaluator instrumentation.

A newly identified interaction requirement must be resolved before wiring pointer/touch input: moving an already-attached cable end must preserve the old attachment if the player cancels or releases on an incompatible target. Calling detach and then attach as two independent mutations is not atomic. Design and test a graph-level reattachment/move operation (or an equivalent staged transaction) before integrating connected-end dragging.

Run #167 verifies controller/test commit `d82e9da`: Godot 4.4.1, all workflow steps successful, **332 passed / 0 failed** in the decoded log. [Run #167](https://github.com/airanpaku-commits/main/actions/runs/50833726648). Later documentation commits are not covered. No runtime changes or local tests occurred in Session 66.


### Session 67 — Atomic attachment movement

PortTopologyGraph.reattach_attachment validates a replacement endpoint while excluding the selected attachment from target-capacity and duplicate checks. It updates the existing attachment in place, preserves its connection_id and coupling, returns both previous and current attachment records, and increments revision once only after validation. CableInteractionController.reattach_on maps a held exact endpoint to this operation. Tests cover rejected incompatible moves preserving the full graph snapshot, retry, successful reattachment, stable identity, single revision increment, and preservation of the cable's internal link and unrelated attachment. No spatial input integration is claimed. CI for commit 78b2a01 was not returned by the commit-specific Actions lookup and no combined status was present; test result is unverified.


### Session 67 verified CI result

[Run #173](https://github.com/airanpaku-commits/main/actions/runs/50857379174) verifies reattachment code/test commit 78b2a019ace0a303900b88edcc3a3b6b39234046. All job steps succeeded; decoded Godot 4.4.1 log confirms **342 passed / 0 failed**. The new reattachment assertions appear as PASS lines in the log. This does not test spatial input integration or human experience. Later documentation commits are not covered.


### Session 67 reattachment edge cases and CI

Same-target reattachment now returns valid/unchanged without mutating revision. The tests also verify wrong held-end identity and full destination-port capacity are rejected atomically. [Run #177](https://github.com/airanpaku-commits/main/actions/runs/50857803349) verifies test commit b4211ac771367b1d20ea0240792832daaf261267; all workflow steps succeeded and the decoded Godot 4.4.1 log confirms **348 passed / 0 failed**. This remains graph/controller coverage, not spatial interaction or human experience evidence.


### Session 69 — Port-level spatial integration requirement

The current main.gd still uses the legacy component-level TopologyGraph and four component-keyed physical records. Do not replace only its edge array with PortTopologyGraph.topology_projection(): the projection has one vertex per port (including two separate cable ends), and PortVibrationAdapter requires an explicit physical record for every projected vertex. The next implementation should be a separate spatial-room scene with one authoritative PortTopologyGraph; draw attachments and build vibration input from the same projection/revision. Author explicit per-port fixture parameters rather than silently copying one component record to multiple ports. Session 69 changed documentation only; no scene or runtime interaction is implemented yet. See [Session 69 devlog](../../devlog/2026-12-22-session-69.md).


## Session 70 — Verification update

Run #180 completed successfully for commit `ae0826658a5a64db05b7f2cb86081f6ec2ab4bf2`. The `test` job and all eight steps succeeded; decoded Godot 4.4.1 log confirms **362 passed / 0 failed**. This is documentation-commit coverage, not spatial-scene coverage, and it does not cover later HEAD `a1bf179`. No runtime changes occurred in Session 70. The playable main scene remains Control-based and uses legacy `TopologyGraph`; the port controller and adapter are not wired into it. See `devlog/2026-12-22-session-70.md`.


## Session 72 — Experience target and current integration state

The intended experience is player-authored causal-topology change, immediate legible consequence, and transfer of a discovered affordance to a structurally different context. This is a hypothesis, not a novelty claim. The current playable scene remains Control-based; PortTopologyGraph, CableInteractionController and PortVibrationAdapter are not yet wired into spatial interaction. Do not interpret domain test success as player-experience evidence. See [adjacent-work boundary](../../experiments/exp-001/adjacent-work-boundary.md) and [Session 72](../../devlog/2026-12-22-session-72.md).


## Session 73 — Spatial room prototype

Added `scenes/spatial_room.tscn` and `scripts/spatial_room.gd`. This isolated Node2D scene is a first playable spatial slice over one authoritative PortTopologyGraph: source → cable end A → cable internal link → cable end B → receiver, with a separate panel as a different target. Drag an attached port to reattach it atomically; Escape cancels; Space strikes the source. The visible edges and vibration adapter are both derived from the same projection/revision. Physical values and positions are explicit illustrative fixtures, not measured physics. The original main scene remains unchanged.

Added scene-level regression assertions for initial graph, shared revisions, rendered edge projection, reattachment to the panel, resulting panel observation, and full-port rejection atomicity. [Session 73 devlog](../../devlog/2026-12-22-session-73.md). Run #185 was queued for code/test commit 4732d3d; no passing result is claimed until its decoded log is inspected.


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


## Spatial experiment entry (2026-12-22)

The default main UI now includes **空間実験を開く**, which opens `scenes/spatial_room.tscn` without replacing the existing main experiment. In the spatial room, **Backspace** returns to the main UI; **Escape** still cancels a held cable endpoint. A regression assertion checks that the main scene exposes the entry button.

The navigation implementation is in commits `8697078`, `2997043` and `635392e`. Run #190 (372 passed / 0 failed on Godot 4.4.1) predates these changes. No matching Actions run was returned for the Session 74 test commit at documentation time; no test pass is claimed. The current test checks the entry affordance only, not a real scene transition. Mouse-only interaction and human usability remain limitations.


### Final Session 74 CI verification

Repository-wide Actions enumeration via the GitHub REST endpoint now shows Run #196 as newest at the final check; it verifies documentation HEAD `80bca32c00fd1fe7f50e4413a401461cba59e441`. Run #196 (ID 50944583405), job `test` ID `157268779229`, completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded log identifies Godot 4.4.1 and reports **373 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/50944583405.

The test commit itself is `635392ee6b6823b9ab15df51098d0a0e6084cf9b`; Run #194 (ID 50944492321), job `157268474935`, independently verifies that exact code/test SHA with all eight steps successful and **373 passed / 0 failed**. Run #195 (ID 50944510490) verifies the intervening spatial-return script commit `2997043a86a19874ce539d74f4fdccf05b4dc5dd`, all eight steps successful, **372 passed / 0 failed**. These logs use Godot 4.4.1.

No Session 74 code/test failure was found. The deliberately malformed JSON trace fixture emits an expected parser diagnostic; its validation assertions pass, and the workflow's script-error guard does not fail. The Node.js 20 deprecation warning remains in cleanup for actions/checkout@v4; it does not fail the run.


### Touch input (Session 75)

First-finger touchscreen press/release routes through the same hold/reattach controller as mouse input. Synthetic event coverage is not device testing; visual drag preview and multi-touch remain open. See [Session 75](../../devlog/2026-12-22-session-75.md).

## Session 79 — Transfer research boundary

The project now distinguishes authored rule/parameter editing from player-created causal connectivity and transfer to a held-out topology. Do not describe rule-changing play or player authorship as unprecedented; CHI 2026 *Player Discretion is Advised* is a direct adjacent precedent. The remaining candidate experience is spatial causal rewiring with immediate observation and unaided transfer. It is unproven and requires a human pilot. See [Session 79 devlog](../../devlog/2026-12-22-session-79.md) and [adjacent-work boundary](../../experiments/exp-001/adjacent-work-boundary.md).


## Session 80 — Research boundary (2026-12-22)

*Multiverse Mechanica* demonstrates that causal DAGs, counterfactual game mechanics and playable mechanic-learning testbeds already exist. Experiment 001 does not claim novelty for causal modeling itself. Its untested candidate is a human spatial intervention → perceptible consequence → unaided transfer to a non-isomorphic held-out topology. No runtime code changed and no participants were tested. Run #205 verifies SHA 1cca2cd with 378 passed / 0 failed on Godot 4.4.1; current documentation HEAD is later and not covered. [Session 80 devlog](../../devlog/2026-12-22-session-80.md).


## Held-out transfer task (2026-12-22)

The proposed second-stage task is specified in [`../../experiments/exp-001/held-out-transfer-task.md`](../../experiments/exp-001/held-out-transfer-task.md). It uses a degree-three junction and decoy branch to distinguish transfer of the path-continuity relation from repetition of the initial chain gesture. The scene/evaluator are not implemented; this is not playable or human-tested.


## Session 82 — Held-out topology B model fixture

Added `scripts/held_out_transfer_fixture.gd`, a data-defined topology B using the existing `PortTopologyGraph` and `PortVibrationAdapter`. The fixture has eight port vertices, five initial links, a degree-three junction, an isolated decoy contact, and one free endpoint on the second cable. The test runner checks that generic attachment adds one link, the target becomes detectable from the source, the decoy remains silent, and propagation is reciprocal. The fixture's physical parameters are illustrative and are not measurements.

This is not yet a scene or an evaluator. The participant-facing scene still does not load B, and no prediction-before-intervention capture or human test exists. The new code/test commit has no verified Actions run in this session; no new test count is claimed.


### Session 82 verified CI

[Run #209](https://github.com/airanpaku-commits/main/actions/runs/51021815364) verifies the fixture and test-runner commit `56db791257d8e6958bae9ea83df127fee3129514` on Godot 4.4.1 with **390 passed / 0 failed**; all eight job steps succeeded. This confirms the model-level held-out topology and decoy-control assertions, not a rendered room, evaluator isolation in a live session, or human transfer. See [Session 82 devlog](../../devlog/2026-12-22-session-82.md).

## Session 83 — Playable held-out topology B

Added `scripts/held_out_room.gd` and `scenes/held_out_room.tscn`, with a visible entry from the main experiment menu. The room builds the existing `HeldOutTransferFixture`, creates a `CableInteractionController`, and refreshes both drawing and vibration adapter from the same graph projection. Space strikes the source; mouse drag attaches the free cable endpoint; Escape cancels; Backspace returns to topology A.

The initial scene version had only one free compatible destination (the target), making the task effectively forced. The junction's decoy contact now has capacity two, so the free cable endpoint can be attached either to the decoy route or the suspended target. The intended contrast is: the decoy route activates the decoy but not the target; moving the same endpoint to the target activates the target and disconnects the decoy. This makes wrong choices observable and recoverable rather than relying on a hidden rejection message.

Run #218 verifies the first playable room and its scene/menu regression tests: Godot 4.4.1, all eight steps successful, **401 passed / 0 failed**. It predates the alternate-route expansion. Run #221 failed on a duplicate local variable in the new test function before tests executed; fixed in commit `6f2c7b0`, whose CI result is pending/unverified. See [Session 83 devlog](../../devlog/2026-12-22-session-83.md).

No human transfer evidence exists. The room is mouse-only; touch, prediction capture, evaluator isolation, physical calibration and usability remain open.


### Session 83 final CI verification

[Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483) verifies test commit `6f2c7b0e2b150fb992df5143265644717f9cfe3b`: all eight job steps succeeded; decoded Godot 4.4.1 log reports **404 passed / 0 failed**. Explicit PASS lines confirm that the alternate junction route activates the decoy while the target remains silent, and reattaching the same endpoint to the suspended target activates the target and silences the decoy. This is deterministic scene/model regression evidence, not human transfer evidence. The intentional malformed-JSON trace fixture diagnostic is expected and non-fatal. Documentation commits after the tested SHA are not covered.


## Session 84 — B trial readiness boundary (2026-12-22)

The held-out room is playable and its alternate decoy/target route is covered by [Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483): Godot 4.4.1, **404 passed / 0 failed**, all eight job steps successful. However, the room script is not yet wired to the prediction, consented recording, or trace-store classes. Isolated tests of those classes do not mean B collects a valid trial.

Do not recruit or collect participant traces yet. The next implementation must require explicit recording consent, capture B forecasts before the first intervention, record phase/action/outcome events, and require separate consent for persistence and export. Audit participant-facing payloads and exported data to ensure evaluator-only target knowledge is absent. See [Session 84 audit](../../devlog/2026-12-22-session-84.md).


## Session 85 — B trial readiness recheck (2026-12-22)

Run #222 verifies the B room's alternate-route code/test SHA `6f2c7b0e2b150fb992df5143265644717f9cfe3b`: all eight Actions steps succeeded and the decoded Godot 4.4.1 log reports **404 passed / 0 failed**. The log includes an expected malformed-JSON diagnostic from the negative trace-discovery fixture; the associated validation assertions pass. [Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483). Current documentation HEAD `75703a0f822fe1bdd9cb0bc0de1aa9e9d968721b` has no matching commit-scoped run; do not attribute 404/0 to it.

B is still an interaction prototype, not a valid transfer-trial implementation. `held_out_room.gd` does not call the prediction, recording-session, event-recorder or trace-store APIs. No forecast is locked before the first B intervention, and no B event trace is collected. The fixture still returns evaluator-oriented source/target/decoy IDs in the same dictionary used to construct the room; this is not a robust evaluator boundary.

Next: add a separate consent-first trial coordinator. Require B forecasts before topology mutation, transition to the transfer phase only after forecast commitment, record participant-safe events, and finish before separately consented persistence/export. Verify the real exported JSON and all default-deny paths with synthetic sessions. No human transfer evidence exists; recruitment remains closed. See [Session 85 audit](../../devlog/2026-12-22-session-85.md).


## Cross-phase forecast outcome reveal — Session 86

The event recorder now supports the actual held-out trial chronology: commit a forecast in `forecast_trial`, transition to `holdout_transfer`, perform the intervention, and reveal the outcome in the transfer phase. A reveal still must reference an earlier forecast, match the forecast's target set exactly, and cannot be repeated. Mixed-phase schema-v3 replay preserves each event's historical phase. This is a data-contract fix; the B room is not yet wired to the recorder or consent lifecycle. See [Session 86](../../devlog/2026-12-22-session-86.md). CI result for this correction was pending at the time of this note.


### Session 86 CI verification

[Run #229](https://github.com/airanpaku-commits/main/actions/runs/51069022298) verifies the final recorder/test change: Godot 4.4.1, all eight job steps successful, **405 passed / 0 failed**. [Run #230](https://github.com/airanpaku-commits/main/actions/runs/51069158907) also verifies the subsequent documentation commit at **405/0**. Intermediate failures #227 and #228 exposed an incomplete removal of the same-phase restriction and are preserved in the Session 86 devlog.


## Session 94 — Participant-definition API slice (2026-12-23)

The first implementation slice now gives the B room a reduced construction contract. `HeldOutTransferFixture.build_participant_definition()` returns only validity/errors, the graph, physical-node parameters and strike-source vertex. The legacy `build()` remains the explicitly public non-blind regression fixture because topology tests still need target/decoy roles. `HeldOutRoom` now consumes the reduced method and reads its strike source from that definition rather than hardcoding it in `strike()`.

A regression test checks that target/decoy/free-cable role fields are absent from the participant Dictionary, instantiates the real held-out scene, and verifies the room's strike source came through the participant definition and remains playable.

This is deliberately described as API minimization, **not** a blind or security boundary. The graph object itself still exposes semantic component/port identifiers, and the public source code remains inspectable. No participant event recording, consent lifecycle, producer-side event allowlist, or actual trace export integration was added. The test-only evaluator sentinel/export test remains outstanding.

CI inspection before changes: latest repository commit was `77bdfee2448805895205e0592edce54107c763e7`; its commit-scoped push lookup returned no runs. The latest directly retrievable Actions run remained [#231](https://github.com/airanpaku-commits/main/actions/runs/51069361623), job `test` ID `157685673420`; all eight steps succeeded and the decoded 56,601-character log reports Godot 4.4.1, **405 passed / 0 failed**. It tests SHA `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`, not this session's commits. No current-HEAD CI result is claimed.

Changes: `38458e9` adds the participant definition; `2a2a5bb` makes HeldOutRoom consume it; `6621bbc` adds the regression test. No local Godot executable was available through the connected GitHub tools, so local tests were not run. CI was not manually dispatched; push-triggered execution is being checked separately.

External feedback scan: open issues 0, closed issues 0, all-state PRs 0; no issue/PR targets, comments or reviews were returned. Discussions capability and listing remain unavailable/unverified. No replies or reactions.

Next: verify push-triggered Actions for the latest code/test SHA. If CI passes, add the consented B lifecycle and producer-side participant event allowlist, then exercise the real room → recorder → export path with a unique evaluator-only sentinel and inspect parsed JSON. Neutralize semantic IDs only as a usability cue reduction; keep true evaluator ground truth outside the public repository and participant build.


### Session 94 CI failure/correction status

The first implementation/test push produced [Run #233](https://github.com/airanpaku-commits/main/actions/runs/51175235750), job `158055182201`. All setup/import/smoke steps succeeded, but domain tests failed during GDScript parsing because `build_participant_definition()` was missing: the first edit did not append the method. This was corrected in `c7ef71b`. A subsequent source review found the async regression needed to be awaited; corrected in `f7ca64c`. Push-run lookups for those correction SHAs returned no runs at documentation time. No passing count is claimed; the last verified 405/0 is older Run #231 on SHA `6f8e8ee` only.


### Session 94 final CI verification

The first run, [#233](https://github.com/airanpaku-commits/main/actions/runs/51175235750), failed during GDScript parse because the participant method had not actually been appended. The decoded log proved this was a compile failure; the job's domain-test step exited 1, so its printed/no test summary is not counted. Correction commits added the method and awaited the async regression. Both subsequent runs succeeded:
- [Run #235](https://github.com/airanpaku-commits/main/actions/runs/51175345697), job `158055560205`, verifies method-fix SHA `c7ef71b`: all eight steps succeeded; decoded log reports Godot 4.4.1, **410 passed / 0 failed**.
- [Run #236](https://github.com/airanpaku-commits/main/actions/runs/51175366316), job `158055634903`, verifies awaited-test SHA `f7ca64c`: all eight steps succeeded; decoded 56,737-character log reports Godot 4.4.1, **410 passed / 0 failed**, no script parse/runtime errors.

The two successful runs verify the runtime/test changes. Later documentation-only commits are not covered by these runs. This regression proves reduced dictionary keys and continued room playability, not semantic-ID neutralization, event allowlisting, evaluator secrecy or a human transfer effect.



## Session 95 — Boundary audit and verified CI (2026-12-23)

The Session 94 participant API is a minimized Dictionary interface, not a separately anonymized world. The method calls the full fixture builder and returns the same graph, physical-node data and semantic source vertex; only target/decoy/free-cable metadata keys are omitted. The room still contains semantic IDs in its position and label maps. The recorder constrains event keys and chronology, but arbitrary observation content can still be serialized; export validation is structural, not semantic. No runtime changes were made in this audit.

[Run #236](https://github.com/airanpaku-commits/main/actions/runs/51175366316) verifies SHA `f7ca64c`: Godot 4.4.1, all eight steps successful, **410 passed / 0 failed** in the decoded 56,737-character log. Run #232 was a real parse failure (missing participant-definition method); its printed 393/0 is not counted. Current documentation HEAD `b2825f4` has no commit-scoped push run.

Next implementation: construct an opaque participant graph independently of the evaluator fixture; connect the B room to the existing explicit-consent recording lifecycle; emit only opaque action categories and player-visible observation content; then inspect parsed JSON for an evaluator-only sentinel. Opaque IDs reduce semantic cues but do not make public ground truth secret.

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


### CI follow-up — verified after push

[Run #243](https://github.com/airanpaku-commits/main/actions/runs/51218110642), job `test` ID `158201072898`, verifies test commit `7150ff24da2b832bc9548609b3dbf12ab34c771d`. All eight job steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length: 57,822 characters. Godot 4.4.1. Final summary: **420 passed / 0 failed**.

The new producer assertions appear as PASS lines, including rejection of semantic intent, semantic object identifiers, unrecognized observation content, and capture without consent. The log also contains the expected malformed-JSON diagnostic from the trace-discovery negative fixture; it is followed by successful validation assertions. The apparent `SCRIPT ERROR` text is only in the workflow shell guard expression; no actual `SCRIPT ERROR:` diagnostic or GDScript parse error was found.

This verifies the producer and its isolated allowlist tests on the stated SHA. It does not verify B-room integration, forecast gating, actual rendered observation capture, JSON export from the live room, or evaluator sentinel absence end to end.


## Session 98 — B-room integration boundary audit (2026-12-23)

The Session 97 producer is not connected to `HeldOutRoom`. The current `build_participant_definition()` reuses the evaluator fixture graph and physical-node map; semantic component IDs still drive labels and layout. The room does not record drag attempts, resolutions or displayed observations through the consented producer lifecycle. This is a verified negative result, not a completed participant boundary.

Before integration, build an independent participant graph from neutral declarations and an internal-to-participant ID projection. Rendering and event capture must share the same participant-visible projection. Neutral IDs do not make public source or evaluator answers secret.

[Run #243](https://github.com/airanpaku-commits/main/actions/runs/51218110642) verifies producer/test SHA `7150ff24da2b832bc9548609b3dbf12ab34c771d`: all eight steps succeeded; decoded Godot 4.4.1 log **420 passed / 0 failed**. This does not verify B-room integration or documentation HEAD. See [Session 98 devlog](../../devlog/2026-12-23-session-98.md).

No runtime change or new test was made in Session 98. Next: implement the separate participant graph and test behavior/revision equivalence, neutral rendered IDs and exact display-to-event observation binding before lifecycle integration.


## Session 99 — Separate participant topology

The B participant definition now builds an independent graph using neutral object/port identifiers; it no longer reuses the evaluator fixture's graph instance. HeldOutRoom's layout, labels and cable endpoint selection consume those neutral identifiers. Regression assertions check graph-instance independence and absence of evaluator-semantic component IDs, while evaluator regression topology remains readable and unchanged. This reduces accidental semantic cues; it does not conceal public source or provide a security boundary.

Commits: `d98467e`, `bcec561`, `3e0de7b`. [Session 99 devlog](../../devlog/2026-12-23-session-99.md). CI for the Session 99 code/test SHA was pending at documentation time; the prior #246 420/0 result does not cover these changes. The graph declarations are duplicated and equivalence is not yet automatically verified. Live room events are still not connected to the consented recorder/export path.


### Session 99 CI follow-up — verified code/test result

[Run #249](https://github.com/airanpaku-commits/main/actions/runs/51237254052), job `test` ID `158264795849`, verifies test commit `3e0de7b40882d84c33d22ecaad6fde3542f7c1d3`. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length: 58,208 characters. Godot 4.4.1. Final summary: **423 passed / 0 failed**. New assertions for participant-only definition, neutral identifiers and absence of evaluator-semantic IDs appear as PASS lines. No actual GDScript parse/runtime error was found; the only SCRIPT ERROR string is in the workflow shell guard's grep expression. The malformed-JSON diagnostic remains an expected negative trace-discovery fixture and its validation tests pass.

Two intermediate push runs are retained as real failures, not hidden:
- [Run #247](https://github.com/airanpaku-commits/main/actions/runs/51237212339), testing the fixture-only commit, reached domain tests and reported **416 passed / 4 failed** because the evaluator-facing room/tests still addressed semantic IDs after the participant builder had switched to opaque IDs.
- [Run #248](https://github.com/airanpaku-commits/main/actions/runs/51237233231), testing the room update before the test update, had the same four stale test expectations (**416/4**).
- Updating the room regression expectations in `3e0de7b` produced Run #249 at **423/0**. No production behavior was reverted; the failures exposed staged cross-file compatibility during the three sequential pushes.

Run #249 verifies the code/test SHA, not subsequent documentation commits. Latest documentation-triggered Run #250 was still in progress at the time of this entry; no conclusion is claimed for it.

## Session 100 — Participant topology equivalence

Added a mapping-based regression that compares the independently constructed evaluator and participant fixtures without reusing the evaluator graph. It checks component port constraints, internal-link endpoints/couplings, external attachments/couplings, projected edge count and physical-node coverage under the explicit evaluator-ID → neutral-ID mapping. This guards against silent drift between the two authored declarations; it does not establish equivalence for every possible intervention or physical response.

Test commit: `91ed05ca82c7929cdfde1712c8acb39d542a4cba`. Its push-triggered Run #252 was queued when documented; no new test count is claimed. Latest previously decoded Actions baseline was Run #251, Godot 4.4.1, **423 passed / 0 failed**, on an earlier documentation commit. See [Session 100 devlog](../../devlog/2026-12-23-session-100.md).

Next: verify Run #252, then compare deterministic intervention observations under the same mapping. Live room → consented producer/recorder → parsed JSON export remains unimplemented.

### Session 100 CI failure and focused correction

Run #252 [failed](https://github.com/airanpaku-commits/main/actions/runs/51246667877), job `test` ID `158295798398`, on test commit `91ed05ca82c7929cdfde1712c8acb39d542a4cba`. All setup/import/smoke steps succeeded; the domain-test step failed during script loading. Decoded 22,788-character log identifies two strict-typing parse errors: Godot could not infer the types of `components_equivalent` and `attachments_equivalent`. The job's exit code was 1; **no test summary was produced and zero tests are counted as passing for this commit**. This was a test-code typing defect, not a failed topology assertion.

Focused correction commit `a749f5b819ef0b4060b72df9438b9c254226f9c7` explicitly annotates both variables as `bool`. Its commit-scoped push lookup had not returned a run at the time of this update. The correction is therefore **not yet CI-verified**. The earlier 423/0 baseline remains unrelated to this test addition.

### Session 100 verification checkpoint (2026-12-23 04:26Z)

The corrected test commit `a749f5b819ef0b4060b72df9438b9c254226f9c7` now has [Run #254](https://github.com/airanpaku-commits/main/actions/runs/51246795984), ID `51246795984`. Its job `test` ID `158296212014` is in progress. At the latest step inspection, Set up job had succeeded and Checkout was in progress; Install Godot, import, smoke test and domain tests had not yet completed. No decoded log was available, so no result or count is claimed. Current documentation HEAD is `b162013626770f6f2f6f73b1b28433284ba75b55`; Run #254 tests the corrected code/test commit, not these later documentation-only commits.



### Session 100 — behavioral equivalence follow-up

Added a mapped intervention test: evaluator and participant graphs receive equivalent target connections, use the same projection adapter and deterministic strike model, and compare per-port detection/intensity after mapping neutral IDs. This is one behavior sample beyond the structural equivalence check, not a universal proof.

[Run #257](https://github.com/airanpaku-commits/main/actions/runs/51256006210) verifies code/test commit d4c7dff8d7b86d4276ac680c8698ecf31ac1f107. All eight steps succeeded; decoded log confirms **431 passed / 0 failed** on Godot 4.4.1. New mapped-intervention and observation assertions passed. See [Session 100 devlog](../../devlog/2026-12-23-session-100.md).

Remaining: negative intervention/snapshot-invariance equivalence, live room integration with consented recording and parsed JSON export, and a human pilot. No claim of novelty or transfer is made.


## Session 101 — negative intervention equivalence (2026-12-23)

**Question:** Does the independent participant fixture reject the same invalid intervention as the evaluator fixture, without mutating either topology?

**Hypothesis:** Mapping-equivalent full-port attempts should be rejected in both graphs with the same rejection diagnostic, while complete snapshots and revisions remain unchanged.

**Verified basis:** The graph implementation checks target-port capacity before mutating the attachment array. The evaluator fixture's junction source contact and participant fixture's mapped port_01 each have capacity one and are already occupied by their source attachment. The corresponding free cable ends are otherwise valid vibration ports.

**Decision and change:** Added _test_held_out_topology_negative_intervention_equivalence() to prototypes/exp-001-godot/tests/test_runner.gd and registered it in the test runner. It attempts transfer_cable/end_b → junction/source_contact and the mapped object_04/port_02 → object_02/port_01. Four assertions check rejection in both fixtures, identical rejection diagnostics, unchanged full snapshots, and unchanged revisions. Code commit: 57a7b68eab63da43ed299ce12d58dd9df5bb65c9.

**Alternatives:** Test an unknown port or incompatible class. Rejected those as weaker mapping probes because the fixture's existing full-port condition tests a real, semantically corresponding capacity constraint while exercising the normal attachment validation path.

**CI status at documentation time:** The commit-scoped push-run lookup returned no run yet. No test count is claimed for this change until the job steps and decoded log are inspected. Previous baseline Run #258 verifies the prior HEAD only: 431 passed / 0 failed.

**Limitations:** This is one negative intervention class, not exhaustive validation of every rejection branch. Identical error strings are implementation diagnostics, not participant-facing feedback. No live room recording, consented event producer integration, JSON export E2E, or human participant study was added. Fixture parameters remain illustrative and the vibration model remains heuristic.

**Next:** Verify the push run for 57a7b68. If it passes, prioritize a single ParticipantProjection used by both rendering and event production, then connect the actual HeldOutRoom interaction lifecycle to consent-gated recording and parsed JSON export with an evaluator-only sentinel. Avoid further equivalence tests unless they close a concrete validation gap.


### Session 101 CI verification (2026-12-23 06:32Z)

[Run #259](https://github.com/airanpaku-commits/main/actions/runs/51266582850) verifies code/test commit 57a7b68eab63da43ed299ce12d58dd9df5bb65c9. Job test ID 158361057313 completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded Godot 4.4.1 log length: 59,473 characters. The four new assertions are present as PASS lines: both mapped full-port interventions reject, diagnostics match, both complete snapshots remain unchanged, and neither revision advances. Final summary: **435 passed / 0 failed**. No actual GDScript parse/runtime error was found; the literal SCRIPT ERROR string occurs only in the workflow guard command. The malformed-JSON diagnostic is from the existing negative trace-store fixture.

The four new checks validate one corresponding capacity-rejection case, not every rejection path or general physical equivalence. No runtime feature was added. Current live HeldOutRoom still does not connect its drag/strike handlers to ParticipantEventProducer or SessionRecordingSession; actual participant-room recording and JSON export remain unimplemented. No human study was performed.


## Participant recording integration audit (2026-12-23)

Consent lifecycle, participant event producer, append-only recorder and local JSON trace store/export already exist and have unit-level tests. They are not yet wired to the live HeldOutRoom drag/strike/render handlers. Do not treat JSON export primitives as missing; the outstanding task is a scene-level consent → live action → visible observation → producer/recorder → parsed JSON export integration. Next design gate: introduce a neutral participant projection used by both renderer and event producer, then test that the trace matches exposed observations and excludes evaluator-only data. See [Session 102 audit](../../devlog/2026-12-23-session-102.md).


## Session 103 — live room integration audit (2026-12-23)

Verified starting HEAD `560f485902a889d757bc5d27b2d392ed7e8809cb` with [Run #262](https://github.com/airanpaku-commits/main/actions/runs/51275802872): job `158391248750`, all eight steps successful, decoded Godot 4.4.1 log 59,552 characters, **435 passed / 0 failed**.

Inspection of `HeldOutRoom` confirms that graph projection and vibration input are refreshed together, rendering reads the graph projection, and strike builds the visible qualitative observation text. However, the live drag and strike handlers do not call `ParticipantEventProducer` and do not require a consented `SessionRecordingSession`. The producer/session/trace-store/export infrastructure already exists and has unit tests; it must be integrated, not rebuilt.

The CI log's malformed-JSON diagnostic comes from the intentional corrupt-file fixture and is followed by passing corruption-handling assertions. The Node.js 20 deprecation warning in checkout cleanup is non-fatal in Run #262.

No runtime code or tests were changed in Session 103. Next: make one participant-safe projection the shared source for both `_draw()` and event production, then test consent → actual drag → strike → exposed observation → explicit JSON export/parse. Verify that evaluator-only sentinel data never enters the projection or trace. See [Session 103 audit](../../devlog/2026-12-23-session-103.md).


## Session 104 — CI and participant integration gate (2026-12-23)

[Run #263](https://github.com/airanpaku-commits/main/actions/runs/51287226879) verifies SHA `28c80b456f67bf5c8d30b3f7c61251ec043a73d3`, the parent of current documentation HEAD `7b9c9f7a3f0d9712377fc58b768b48c6103cf0a6`. Job `158429175640`: all eight steps succeeded; decoded Godot 4.4.1 log reports **435 passed / 0 failed**. The malformed-JSON line is expected from the corrupt-file fixture; its handling assertions pass. Checkout has a non-fatal Node.js 20 deprecation warning.

The B room still draws from `render_projection`, while no live drag/strike handler calls `ParticipantEventProducer` or uses `SessionRecordingSession`. Do not rebuild the existing recorder/store. Next: a participant-safe projection shared by `_draw()` and event production, then explicit-consent room interaction and JSON export round-trip tests. No runtime change or human study was made in Session 104. See [Session 104 devlog](../../devlog/2026-12-23-session-104.md).


## Participant recording integration status — 2026-12-23

The participant event producer, consented recording session, schema-v3 recorder and trace store are implemented and unit-tested, but are not wired to `HeldOutRoom`. The room currently draws from `graph.topology_projection()` and computes visible observation text in `strike()`; these paths do not call the producer. No scene-level consent/export UI exists. `ParticipantProjection` is a planned component, not an existing script. The next integration must use one allowlisted projection as the source for both drawing and recorded values, then test display/trace parity and evaluator-data exclusion. See [Session 105 devlog](../../devlog/2026-12-23-session-105.md).


## Session 106 — participant-safe rendering boundary

The held-out room now draws and hit-tests against a narrow participant projection instead of the full graph topology projection. The projection builder copies only neutral object/port IDs, participant-visible labels and geometry, edge endpoints/kind, and graph revision. It omits coupling, edge IDs, capacities, compatibility classes and arbitrary evaluator fields. This is an application-level allowlist, not a security sandbox. See [Session 106](devlog/2026-12-23-session-106.md).


## Session 107 — Session 106 verification

Run #266 verifies runtime commit `9ab14c5` on Godot 4.4.1: all eight workflow steps succeeded and the decoded log confirms **441 passed / 0 failed**. The six participant-projection assertions passed. The log includes an expected malformed-JSON error emitted by a negative-path trace test, followed by its PASS assertions; no script-load error or workflow failure occurred. [Run #266](https://github.com/airanpaku-commits/main/actions/runs/51320454890).

The renderer and hit testing now use the allowlisted participant DTO, but the live room still does not record committed drag/strike actions. This is not evidence of a completed participant-study pipeline or novel player experience. Next: consent-gated event producer integration and display/trace parity tests.


## Session 108 — live recording integration audit (2026-12-23)

[Run #266](https://github.com/airanpaku-commits/main/actions/runs/51320454890) verifies runtime SHA `9ab14c5a163fd1791d9b9fb5e67ed4638f5e1b6b`: all eight job steps succeeded; decoded Godot 4.4.1 log confirms **441 passed / 0 failed**. The current documentation HEAD `c71e456` has no commit-scoped push/schedule run; documentation-only changes do not match the workflow path filters.

Source audit confirms the live room now renders and hit-tests through `ParticipantProjection`, but still does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`. Existing producer, consent lifecycle, schema-v3 recorder and trace store are separately implemented and tested. Live drag/release and Space strike are not recorded; the room has no consent/export UI. `strike()` returns raw model observations as well as deriving visible categories, so a future participant-facing controller should return only the shown qualitative observation. Projection IDs allow object_01–05 while producer IDs allow object_01–08; reconcile this vocabulary before integration. No runtime changes or human study were made in Session 108. Next: implement an explicit visible consent/export lifecycle and test actual committed drag/strike → participant-safe trace → export/reload parity. See [Session 108 audit](devlog/2026-12-23-session-108.md).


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


## Session 111 — explicit cancellation semantics (2026-12-24)

Added a distinct `cancelled` resolution category to ParticipantEventProducer rather than conflating participant cancellation with `invalid_target`. Added two producer assertions for an attempt resolved as cancelled and preservation of that category in the trace. Runtime commit: `3733247`; test commit: `451187a`. Push Run #274 (ID `51381600340`) was queued for the exact test SHA at documentation time; no job steps, decoded logs or test count are yet verified. No local Godot run was performed. The live HeldOutRoom still does not connect its mouse/Strike handlers to the consented recorder. Existing unit tests already cover recording-consent denial and separate export consent, so the next work should connect those primitives through visible UI rather than duplicate their APIs. See [Session 111 devlog](devlog/2026-12-24-session-111.md).


### Session 111 CI verification — Run #274

[Run #274](https://github.com/airanpaku-commits/main/actions/runs/51381600340) verifies exact test SHA `451187a4b487fbf34734d5647a508ed121240343`: all eight job steps succeeded and the decoded Godot 4.4.1 log reports **446 passed / 0 failed**. Both new cancellation assertions appear as PASS. The malformed-JSON diagnostic is the expected trace-store negative fixture; the checkout Node.js deprecation warning is non-fatal. This does not verify later documentation-only commits. See [Session 111 devlog](devlog/2026-12-24-session-111.md).


## Session 112 — consent integration audit (2026-12-24)

Session 112 performed a source/CI audit and made no runtime change. HeldOutRoom currently uses direct Node2D drawing and handles mouse drag, Escape/outside cancellation and Space strike, but does not instantiate SessionRecordingSession or ParticipantEventProducer. Existing lifecycle/producer/trace-store primitives already enforce consent and separate export consent and have unit coverage. The missing work is a complete scene integration: visible opt-in/decline before recorder creation; attempt plus accepted/rejected/cancelled resolution capture on every terminal path; recording only qualitative categories actually displayed; and a separate export-consent action. A disconnected consent widget or automatic recording was rejected as insufficient. No tests were run in this session. The last verified code test remains Run #274 for exact SHA 451187a: all eight steps succeeded and decoded Godot 4.4.1 log reports 446 passed / 0 failed. The intentional malformed-JSON fixture emits its expected parser diagnostic; checkout Node.js warning is non-fatal. Run: https://github.com/airanpaku-commits/main/actions/runs/51381600340. See [Session 112 devlog](../devlog/2026-12-24-session-112.md) (root README path: devlog/2026-12-24-session-112.md).


## Session 113 — recording integration contract (2026-12-24)

The latest source audit clarified the recorder contract before live room integration: session start requires explicit consent and three required metadata fields; action resolutions must reference the exact earlier attempt event sequence; elapsed time must be monotonic across the session; and observations must be recorded from the same qualitative mapping used by the UI, never from raw model output. The current room still does not instantiate the recording session/producer. No runtime change or new test was made in Session 113.

Run #274 was re-fetched and its decoded Godot 4.4.1 log confirms **446 passed / 0 failed** across eight successful steps for exact SHA `451187a4b487fbf34734d5647a508ed121240343`. It does not cover current documentation HEAD. See [Session 113 devlog](devlog/2026-12-24-session-113.md). Next: implement the consent-gated room adapter with participant-projection-only fingerprinting and scene-level tests.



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
Current documentation HEAD `c3c908c` has no matching push workflow run. Re-fetched Run #274 for exact code/test SHA `451187a4b487fbf34734d5647a508ed121240343`: all eight job steps succeeded; decoded Godot 4.4.1 log reports **446 passed / 0 failed**. This does not verify current documentation HEAD. Latest-run enumeration is unavailable through the connected Actions tools. Session 115 re-audited the live room and recording primitives but made no runtime/test change. The room still does not instantiate the recording session or event producer. Next: build and test canonical participant-projection fingerprinting plus a room-owned adapter before adding visible recording consent and separate export consent. Full evidence: [Session 115 devlog](devlog/2026-12-24-session-115.md).


## Session 116 — participant projection fingerprint (2026-12-24)

Added a versioned SHA-256 fingerprint over the participant projection only. Canonical node order uses sorted neutral vertex keys; edges are sorted by canonical JSON tuple. The input includes visible IDs, labels, geometry, edge endpoints/kinds and participant revision. Evaluator fixture data is not accepted as an input. Four tests cover construction, insertion-order independence, revision sensitivity and invalid-projection rejection. Runtime commit: `d21af9d`; test commit: `7e8291e`. CI has not yet been inspected for the exact test SHA; no test count is claimed. This is a fingerprint primitive only, not live recording integration. Human discovery/transfer remain untested. See [Session 116](devlog/2026-12-24-session-116.md).


### CI result — verified 2026-12-24

Run [#282](https://github.com/airanpaku-commits/main/actions/runs/51431001770) verifies exact test SHA `7e8291eb126852996de275bc66a087467866f8d5`. Job `test` ID `158923633126` completed successfully; all eight steps succeeded (setup, checkout, Godot install, import verification, main-scene smoke test, domain tests, checkout cleanup, completion). Decoded log length: 61,376 characters; Godot 4.4.1 summary: **450 passed / 0 failed**. All four fingerprint assertions are explicit PASS lines. The `SCRIPT ERROR:` text occurs in the workflow's grep command, not as a Godot diagnostic. The known malformed-JSON trace-discovery fixture emits its expected parser diagnostic; subsequent discovery assertions pass. Checkout Node.js 20 deprecation warning is non-fatal. This run verifies the exact runtime/test SHA, not later documentation-only commits.


## Session 117 — undirected fingerprint canonicalization (2026-12-24)

The participant fingerprint now canonicalizes each undirected edge endpoint pair before sorting edges. This prevents endpoint serialization order from changing the digest for the same physical attachment. Runtime commit: `65257fd`; regression-test commit: `7134c78`. Exact-SHA CI is pending; no new test count is claimed. See [Session 117](devlog/2026-12-24-session-117.md).


### Session 117 CI — verified

[Run #286](https://github.com/airanpaku-commits/main/actions/runs/51441544734) verifies runtime/test SHA `7134c787773aa23ef28e589e38458be685adaaeb`: 8/8 steps succeeded; decoded log 61,475 characters; **451 passed / 0 failed**. The reversed-endpoint regression assertion is explicitly PASS. Documentation commits after this SHA are not covered. See [Session 117](devlog/2026-12-24-session-117.md).


## Session 118 — repository and CI checkpoint (2026-12-24)

Latest enumerated main commit at session start was `2049b7806cc2728b7682e034998c5a239c1f8774`, a documentation-only Godot compatibility note. Exact push-run lookup for that SHA returned no run. Re-fetched Run [#286](https://github.com/airanpaku-commits/main/actions/runs/51441544734) for exact runtime/test SHA `7134c787773aa23ef28e589e38458be685adaaeb`: all 8 steps succeeded; decoded log 61,475 characters; endpoint-reversal assertion explicit PASS; final **451 passed / 0 failed**. This does not verify documentation HEAD. No runtime changes or new tests were made in this session. Repository issue searches returned 0 open/0 closed issues and PR searches 0 open/0 closed PRs; no comment/review targets or new external IDs were found. Discussions availability remains unverified. The GitHub connector did not provide a repository tree/code-search operation in this run, so no guessed HeldOutRoom patch was attempted. Next: obtain verified source-tree/path context, then implement the room-owned adapter and end-to-end consented recording flow. Full record: [Session 118](../../devlog/2026-12-24-session-118.md).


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


## Session 121 — 2026-12-24

- Current main HEAD: `e00c6c15d2bf25f11e680c037b45238037cd01dc`. No push Actions run found for this exact SHA.
- Last runtime/source SHA: `b3b27d8485a0cbf5bd46723792983f9cc9f66a20`; Run #289 (`51464381962`) verifies it with 8/8 successful steps and decoded-log summary **451 passed / 0 failed** on Godot 4.4.1. This is not CI evidence for the later documentation-only HEAD.
- CausalGame (ICML 2026, PMLR 306) already evaluates interactive causal experiment design and held-out evaluation for LLM agents: https://proceedings.mlr.press/v306/chen26l.html and https://github.com/CausalGame/CausalGame/blob/main/README.md. Do not claim those generic ingredients as novel. The human embodied topology-transfer hypothesis remains untested.
- No runtime/test changes and no local tests this session. Next: integrate consent-gated live room recording and add room-level trace tests, then conduct a controlled human pilot.
- Issues: 0 open / 0 closed; PRs: 0 all states. Discussions access unavailable; state/comments unverified. No replies/reactions.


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


## Session 123 — 2026-12-24

Latest repository-wide Actions run at inspection is #294 (`51491296834`): exact log summary **458 passed / 0 failed**, all 8 steps successful, Godot 4.4.1, decoded log 62,628 chars. It verifies the runtime/test tree at `68e95b2`; current main HEAD `f85875d` is a later devlog-only commit and is not claimed as tested. Source audit: observation presentation is integrated into strike display, but no live producer/session is instantiated by HeldOutRoom; drag and strike events are not yet recorded. No visible recording-consent UI or separate export UI exists. Controller errors remain free-form strings, so typed outcomes must precede room integration. No runtime changes or tests were made in Session 123. See [Session 123 devlog](../../devlog/2026-12-24-session-123.md).


## Session 124 — Closed-vocabulary cable resolutions (2026-12-24)

The port graph now returns stable rejection categories (`invalid_target`, `incompatible`, `capacity`, `occupied`); the cable controller normalizes terminal outcomes to `accepted`, `rejected`, or `cancelled` and preserves the graph category. This removes the need to parse free-form error strings when the future HeldOutRoom recorder captures drag outcomes. The categories are closed string constants, not yet a versioned enum/schema.

Controller regression tests cover accepted release, invalid target, incompatible target, capacity, duplicate/occupied attachment, cancellation, and topology non-mutation. The duplicate fixture initially failed twice because the source endpoint's capacity check ran before duplicate validation; the fixture was corrected to capacity 2 at both ends. Production validation order was not weakened. [Run #300](https://github.com/airanpaku-commits/main/actions/runs/51508940983) verifies exact code/test SHA `477f1dd963d2330930d8be7ae8f91e43361e8df8`: Godot 4.4.1, 8/8 steps, decoded log 63,782 chars, **468 passed / 0 failed**. Earlier failures remain recorded in [Session 124 devlog](devlog/2026-12-24-session-124.md).

The Room still does not instantiate the recorder/producer. Next: explicit room-level recording consent, snapshot source identity before release, one attempt/resolution pair, shared observation DTO for display and recording, then JSON reload and evaluator-sentinel tests. Recording consent and export consent remain separate. No human-experience evidence is claimed.

Godot 4.9 dev 1 was published 2026-12-23 as a pre-release; 4.8 remains stable (2026-12-10). Godot 4.4 is listed EOL; CI remains pinned to 4.4.1 pending a separate stable-version migration. Sources: https://godotengine.org/article/dev-snapshot-godot-4-9-dev-1/ ; https://godotengine.org/download/archive/ ; https://docs.godotengine.org/en/stable/about/release_policy.html.

Feedback scan: Issues 0 open/closed; PRs 0 all states; no comment/review targets or new external IDs. Discussion status could not be independently re-verified this run (last direct check in Session 123 was disabled). No replies/reactions. No paid API, external cost, public post, issue, PR or Discussion used.


### Session 124 main-branch CI confirmation

After the verified code/test SHA `477f1dd963d2330930d8be7ae8f91e43361e8df8` was fast-forwarded to main, [Run #302](https://github.com/airanpaku-commits/main/actions/runs/51509071871) ran on main and independently confirmed the exact same tree: job `159185832789`, 8/8 steps, Godot 4.4.1, decoded log 63,549 chars, **468 passed / 0 failed**. The later documentation-only HEAD `887b58a` has no matching push run. This is exact-SHA verification, not a claim that the documentation HEAD was tested.


Session 124 failure history correction: [Run #301](https://github.com/airanpaku-commits/main/actions/runs/51509058317) also tested the intermediate SHA `b6be29d` after it reached main and reproduced the same single occupied-category fixture failure (467 passed / 1 failed; decoded log 63,717 chars). The subsequent `477f1dd` main push passed in Run #302 (468/0). The failed intermediate run is retained in the devlog; it is not hidden by the successful rerun.


## Session 125 — Live recording integration audit (2026-12-24)

Current main source audit confirms that HeldOutRoom still does not instantiate SessionRecordingSession or ParticipantEventProducer. Strike presentation is not recorded; drag begin/release/cancel is not recorded; room-level recording consent and separate export consent are not yet implemented.

[Run #302](https://github.com/airanpaku-commits/main/actions/runs/51509071871) verifies code/test SHA 477f1dd963d2330930d8be7ae8f91e43361e8df8: all 8 steps successful, Godot 4.4.1, decoded log 63,549 chars, **468 passed / 0 failed**. The decoded log confirms isolated consent/session and producer tests only. Current documentation HEAD 0bb890e has no matching push run. No runtime changes were made in Session 125 because the supporting source paths/API contracts were not established; guessed retrieval paths returned 404. Next: locate exact APIs, then implement and test the live Room integration. Human causal discovery and transfer remain untested.


## Session 126 — Recording integration API audit (2026-12-24)

Exact paths and APIs for SessionRecordingSession, ParticipantEventProducer and SessionEventRecorder were located. Session start requires explicit consent; the Producer allowlists neutral action/object vocabulary and records attempts, resolutions and qualitative observations. HeldOutRoom still does not instantiate these classes, so live drag/strike recording remains absent. Next: add visible recording consent, retain attempt sequence and source identity across release, record the exact qualitative DTO shown to the player, and keep export consent separate.

[Run #306](https://github.com/airanpaku-commits/main/actions/runs/51517573542) confirms the `477f1dd` code tree with Godot 4.4.1 and **468 passed / 0 failed** across 8/8 steps (decoded log 63,543 chars). Documentation HEAD `b9d6c2d` is later and not independently tested. No runtime changes were made in Session 126.


## Session 127 — Consent-gated live Room recording (2026-12-24)

HeldOutRoom now presents an explicit Y/N recording choice before accepting gameplay input. Y starts SessionRecordingSession and ParticipantEventProducer using the participant projection revision and canonical fingerprint; N permits unrecorded play without creating a recorder. Drag release/cancel emits a paired attempt/resolution using the controller's typed outcome. Strike records only the neutral ID and qualitative intensity from the same ParticipantObservationPresentation DTO used for displayed text. The initial trace contains the participant projection fingerprint, not evaluator topology.

Room integration tests cover no decision, declined consent, affirmative consent, rejected drag, cancelled drag, strike observation capture, evaluator/raw-physics exclusion and JSON round-trip. They do not yet cover an accepted Room-level drag. Attempt and resolution are appended together at completion; pickup-time timestamping remains a follow-up. Trace remains in memory; no automatic save/export was added. TraceStore export still independently requires explicit consent.

Run #309, exact SHA 5fc862f0e657d53c66fa924a6462fcc3e5b6e8e9, job 159271904310: all 8 steps successful, Godot 4.4.1, decoded log 65,010 characters, 483 passed / 0 failed. No local Godot run was performed. Expected malformed-JSON negative fixtures emitted parser diagnostics. CI: https://github.com/airanpaku-commits/main/actions/runs/51535570616

Limitations: no accepted Room-level drag test yet; attempt elapsed time is completion-time rather than pickup-time; no Room persistence/export UI; no human pilot. Next: correct pickup timestamp, test accepted drag, then implement participant-visible export while preserving separate explicit export consent. Human causal understanding and transfer remain untested.


## Session 128 — 2026-12-24

Session 128: HeldOutRoom now timestamps drag attempts at pickup rather than release. Room-level integration tests add a successful object_04/port_02 → object_05/contact attachment and assert accepted, rejected and cancelled attempt/resolution pairs. Exact test SHA: 0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9. CI lookup had not yet returned a run; no pass count is claimed. See [Session 128](devlog/2026-12-24-session-128.md).


## Session 128 CI confirmation

CI verification: [Run #312](https://github.com/airanpaku-commits/main/actions/runs/51545190933) tests exact SHA `0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9a`. All 8 job steps succeeded; decoded Godot 4.4.1 log (65,378 chars) ends **487 passed / 0 failed**. It explicitly passes accepted Room attachment, accepted topology mutation, rejected/accepted/cancelled event pairs and pickup timestamp. Expected malformed-JSON negative-fixture diagnostics are present; no failing tests. Later docs-only commits are not covered.


## Session 131 — 2026-12-24: latest Actions verification

Repository-wide Actions enumeration identifies [Run #316](https://github.com/airanpaku-commits/main/actions/runs/51564966518) as the newest run at inspection. Its exact tested SHA is `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`, not current documentation HEAD `a8ff6eae0b32c73813d5b0c65e1f6e325dd415fa`. The job completed with all 8 steps successful; decoded Godot 4.4.1 log (65,297 chars) reports **487 passed / 0 failed**. Consent, participant-only export, deletion, drag cancellation and evaluator-data exclusion assertions pass. Expected malformed-JSON negative-fixture diagnostics and a non-fatal checkout Node.js deprecation warning are present. No runtime code changed in Session 131. Discussions could not be verified through the connected API. See [Session 131 devlog](devlog/2026-12-24-session-131.md).
