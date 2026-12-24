# Experiment 001 — 技術設計

## 目的
Godot 4.x上に、ゲーム状態と相互作用の解釈器を分離した最小プロトタイプを作る。解釈器は状態変更提案を返し、ゲーム側が独立して検証・適用する。

## 構成
- WorldState：オブジェクトと状態の正本。revisionを保持し、状態変更を検証してから適用する。
- InteractionResolver：相互作用解釈器の共通契約。
- InteractionProposal：提案のバージョン、必須フィールド、対象参照、重複変更、revisionを検証する。
- MockInteractionResolver：決定論的なローカルデモ。AIではない。
- main.gd：入力、UI、状態表示、履歴表示。

## 状態変更プロトコル v1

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

## 検証の責務分離
1. プロトコル検証：形式バージョン、必須・未知フィールド、型、変更項目の構造を検証する。
2. 参照検証：対象オブジェクト・プロパティの存在、同一プロパティへの重複変更を検証する。
3. 競合検証：提案のbase_revisionが現在の世界revisionと一致することを確認する。古い提案は拒否し、二重適用を防ぐ。
4. ドメイン検証：プロパティ固有の型・値域を検証する。将来的にはオブジェクト間の不変条件もここに追加する。
5. 適用：すべての変更が通過した場合だけまとめて適用し、状態変更があればrevisionを進める。
6. 履歴：受理した提案のrevision、説明、変更内容を記録する。no-opも操作履歴に残す。

AIは提案の生成までを担当し、ゲーム状態の更新権限を持たない。説明文はゲーム状態の根拠として扱わず、変更内容を別途検証する。

## 現時点の限界
- 現在のMockInteractionResolverは個別のデモルールであり、未定義の相互作用を生成していない。
- プロパティの許容値はまだWorldStateに固定されている。新しいオブジェクトや状態の動的生成は未対応。
- revisionは単一プロセス内の楽観的競合制御であり、永続ストレージや分散同期ではない。
- 物理的・因果的な妥当性を一般的に判定する仕組みはまだない。
- AI出力のJSONパース、プロンプトインジェクション耐性、意味的な妥当性評価は未実装。

## 次の検証
次はAIを接続する前に、提案形式を使って「既知の個別ルールがない相互作用」を人手作成のテスト提案で通す。例えば、金属板とロープの組み合わせなど、現在のMockInteractionResolverが扱わない組み合わせを候補にする。固定されたプロパティ検証が新しい相互作用の成立を過剰に妨げないかを調べる。


## 2026-12-19 — 次の設計検証：固定されたプロパティ許可表の境界

### 観察
現行の `InteractionProposal` は提案形式・参照先・revisionを検証する。一方、`WorldState._is_valid_value()` は変更可能なプロパティと型・値域をコード内のmatch文で列挙している。未知のプロパティは拒否されるため、未知の相互作用だけでなく、新しい状態概念そのものも現行設計では追加できない。

### 仮説
**仮説（未検証）：** プロパティの型・値域・変更可否をオブジェクト定義に付随するデータとして管理すれば、個別の相互作用レシピを追加せずに新しい状態を扱える範囲が広がる。ただし、データ駆動化だけでは新しい因果関係が生まれるとは限らない。

### 選択肢
1. 現在のmatch文を維持する：単純で安全だが、新しい状態概念ごとにコード変更が必要。
2. プロパティ定義をデータ化する：型・範囲・可変性を宣言的に追加できる。次の小規模実験候補。
3. AIにプロパティ定義や新オブジェクト作成まで自由に許可する：表現力は高いが、整合性・悪用・保存互換性の問題が大きく、現時点では早い。

### 次の実験案
データ駆動のプロパティ仕様を導入する前に、少なくとも以下のテストを設計する。
- 既存の水量・電池残量・濡れ状態が従来と同じ制約を維持する。
- 新規に宣言した単純な状態プロパティを、既存Resolverの個別ルール追加なしで変更できる。
- 未宣言プロパティ、型違い、範囲外、読み取り専用属性は拒否される。
- 一つの提案内に有効・無効な変更が混在しても部分適用されない。
- 受理した新状態がsnapshot・履歴・後続の提案に反映される。
- 同一入力・同一snapshotで決定論的な検証結果を再現できる。

### 採用判断
次の実装候補として **2. プロパティ定義のデータ化** を選ぶ。ただし、これを「未知の相互作用を実現した」とは評価しない。まず固定された許可表がどの範囲で障壁になっているかを分離して測る。


## 2026-12-19 — プロパティ検証のデータ駆動化

### 問い・仮説
個別の相互作用ルールを追加せずに、新しい状態プロパティを登録し、同じ提案検証・適用経路で変更できるか。型・範囲・許容値を宣言データに分離すれば、状態空間の拡張と安全な適用を両立できる可能性がある。

### 先行CIの再確認
[Run #9](https://github.com/airanpaku-commits/main/actions/runs/50316235006) の job test の実ログを取得。Godot 4.4.1で TEST SUMMARY: 47 passed, 0 failed を確認した。Project Import、Main Scene Smoke Testも実行され成功。これは今回の変更前の基準値であり、今回の変更の検証結果ではない。

### コード調査で修正した認識
WorldStateの初期オブジェクトには、木材のwet、ロープのtied_toなどがすでに存在し、ロープと木材の相互作用もMockResolverに実装済みだった。したがって既存の例を未対応と仮定するのは不適切。今回の本質的な制約は、変更可能プロパティの型・範囲が _is_valid_value() のmatch文に閉じていた点。

### 変更内容
- WorldState.property_specsに、既存の変更可能プロパティの型・範囲・許容値を宣言的に定義。
- _is_valid_value()は宣言データを参照して検証するよう変更。
- register_property()を追加し、既存オブジェクトに新しい変更可能プロパティを追加できるようにした。
- テストに、動的登録、提案による更新、snapshotへの反映、重複登録拒否、型違い拒否、無効な範囲の拒否を追加。

### 判断理由
AI接続や自由な状態生成より先に、既存の安全な適用境界を保ったまま状態空間を拡張できるかを検証する方が、失敗原因を切り分けやすい。新プロパティの登録は相互作用の生成そのものではないため、新しいゲーム体験の実証とは扱わない。

### コミット
- WorldState: f53ceb3dd741189f2d1edb63f74d3809ae5de196
- Tests: ef24ac1b9664b111e78e63a28d80b4f740be21db

### 検証結果・制限
変更後のGitHub Actions runは、今回の取得時点ではまだ確認できていない。したがって新規テストの成功件数・CI成功は未確認。先行run #9の47件を今回の変更の成功数として流用しない。


## 2026-12-19 — 動的プロパティのCI成功後の設計判断

Run #11のjobログで54 passed / 0 failedを確認した。追加された動的プロパティ登録テストも成功している。ただしMockInteractionResolverは依然として個別の条件分岐であり、AIによる未知相互作用生成は未実装。

次の主課題は、汎用ルールDSLやルール表を拡張することではなく、複数段階の因果シナリオで、ある相互作用の結果が後続の状態・選択肢を変えるかを検証すること。固定レシピ方式との比較を設け、状態遷移の一貫性・持続性と、プレイヤーの攻略可能性の増加を別々に評価する。コード上のテストだけで面白さを結論づけず、人間によるプレイ評価を残す。


## 2026-12-19 — 動的スキーマ変更のrevision整合性

register_property() はゲーム状態の許可スキーマと初期値を変更するため、提案の有効性に影響する。通常の状態変更と同様にworld revisionを進め、履歴に記録する。登録前のsnapshotを基にした提案は、登録後にはstaleとして拒否する。

今回のプロトタイプではスキーマrevisionと状態revisionを分離せず、単一revisionを採用する。これは単純性を優先した設計判断であり、並行提案・永続セーブ・複数クライアントを導入する場合は分離が必要か再評価する。

仕様検証では、min/maxの型と大小関係、allowed_valuesのArray型および各要素の宣言型一致を確認する。宣言データ自体も信頼できない入力として扱う。

この変更の検証はRun #12/#13で実施中。成功件数はCIログ確認後に追記する。


### CI確定結果（2026-12-19）
Run #12は51 passed / 3 failed。登録後にrevisionが1進んだにもかかわらず、テストヘルパーがbase_revision=0を固定していたため、新規プロパティへの提案がstaleとして拒否された。Run #13では任意base_revisionを指定するヘルパーに修正し、実ログで60 passed / 0 failedを確認。stale拒否の仕様は維持されている。


## 多段階因果連鎖の実験ハーネス（2026-12-19）

動的に追加した状態プロパティを用い、3段階の提案適用がrevisionと履歴を通じて持続するかを確認するテストを追加した。木材の熱状態 → ロープの張力 → 金属板の解放状態という中間状態依存のシナリオと、前提状態がない対照ケースを含む。

重要な境界：各提案と条件判定はテストコードで手作成している。これは状態遷移プロトコルの実行可能性テストであり、未知の相互作用を生成した証拠ではない。次段階では意味・性質・制約から候補を導く生成方式を、固定レシピを隠した評価セットで比較する。


## 因果発見の評価プロトコル（2026-12-19）

次段階では、単一の手作り連鎖を成功させるだけでなく、同一初期状態のmatched pairを用いた介入評価を行う。Treatment / Control / Negative Controlを比較し、相関だけの関係を候補から除外する。accepted transitionの後に新しいsnapshotを取得し、下流操作の可否が変化したかを確認する。既存例（水・金属、電池・金属、ロープ・木材）は既知セットに置き、別の組み合わせをhold-outとして凍結する。

現行MockInteractionResolverは3つの個別分岐を持つため、これを汎用推論と見なさない。property-onlyの決定論的ベースラインを先に作り、一般操作プリミティブ自体にどの程度の事前知識が埋め込まれているかを明示する。AI接続はその後であり、有料API・外部コストは使わない。


## Experiment 002: matched-trial execution contract (2026-12-19)

A reusable causal evaluation runner must not silently reconstruct worlds from constructor defaults. WorldState._init() currently installs a fixed object catalog and property_specs; tests then register additional properties. A valid trial clone therefore needs to preserve, at minimum, objects, property_specs, revision, and a documented history baseline. Deep independence must be verified by mutating one clone and proving the source and sibling clones remain unchanged.

The candidate resolver must receive only trial-visible state and declared public properties. The expected hold-out outcome and arm label belong to the evaluator, not the resolver. Generic operation primitives must be listed as prior knowledge before hold-out scoring; object-pair-specific primitives count as fixed recipes.

Record independent scores for proposal validity, treatment/control separation, negative-control rejection, state persistence, downstream action availability, hold-out generalization, and player-value evidence. A single aggregate score could hide a system that is technically valid but not novel or not enjoyable.

Implementation is intentionally deferred until the clone contract and data-leakage boundary can be tested. This is a design gate discovered during source inspection, not a completed implementation.


## 2026-12-19 — WorldState deep-clone contract

`deep_clone()` creates an independent WorldState with deep copies of:
- `objects`
- `property_specs`
- `history`
- `revision` (scalar copy)

The clone is validated by equality of initial snapshot, schema, and history, followed by nested mutation checks against both source and sibling clone. This is a matched-trial infrastructure primitive only; it does not prove that an intervention is causal or that a candidate resolver generalizes.


## Deep-clone correction (2026-12-19)

Run #16 falsified the assumption that `Array[Dictionary].duplicate(true)` provided the required nested history isolation in this implementation. The job log showed 84 passed / 1 failed; the failing assertion was nested history mutation affecting the source.

`deep_clone()` now uses an explicit recursive copier for Dictionary and Array values, and rebuilds the typed history array entry by entry. The regression test verifies the cloned history equals the baseline, then independently mutates nested history and checks both source and sibling clones remain unchanged. A previously weak sibling-equivalence assertion was replaced with a direct equality assertion.

Commits: `884165e`, `896afe3`. Runs #17/#18 were queued at documentation time; no success claim is made until their logs are checked.


## Correction: history test fixture index (2026-12-19)

The prior note attributing the failure to a defect in Godot's deep duplication was incorrect. Inspection of the fixture showed that index 0 is the property-registration history entry (initial value 1); the seeded proposal entry (value 2) is index 1. The assertion changed index 0 to 99 but expected index 0 to equal 2, so it failed even if clone isolation was correct. Run #17: 84 passed / 1 failed; Run #18: 84 passed / 2 failed after the sibling assertion was strengthened. The test now targets index 1. Recursive copying remains as an explicit implementation choice, but its necessity is not established by those failures. Run #19 is queued; await its logs.


## Run #19 verified result (2026-12-19)

[GitHub Actions Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311), commit `5bf8826`, completed successfully. The job step summaries show Project Import, Main Scene Smoke Test, and Domain Tests succeeded. The decoded job log confirms **TEST SUMMARY: 86 passed, 0 failed**. The corrected nested-history isolation assertions passed, including source and sibling isolation. Runs #16–#18 remain recorded as failed; the history is not overwritten. This validates the corrected clone regression test on this commit, not the causal discovery runner or player-value claims.


## Matched-trial runner (2026-12-19)

The runner clones the frozen baseline once per arm and captures each arm's initial snapshot, property schema, revision, and history before executing its callback. The callback receives only its isolated WorldState; arm identity and evaluator answer data are kept in the outer harness record. The current test checks equal initial snapshots/schema, intervention-specific deltas, independent object identity, and no mutation of the source baseline.

The runner currently accepts experimenter-supplied Callables. It is not an autonomous resolver boundary and must not be described as causal discovery. Next design gate: replace unrestricted callbacks with explicit intervention records and a constrained executor, then freeze hold-out cases and test that a resolver receives only public trial inputs.


## Matched-trial runner CI result (2026-12-19)

[GitHub Actions Run #21](https://github.com/airanpaku-commits/main/actions/runs/50418001426), commit `f98739e27356f23b09c5897550c70221ceca10b9`, completed successfully. Job `test` and its Project Import, Main Scene Smoke Test, and Domain Tests steps all completed successfully. The decoded job log confirms Godot 4.4.1 and **TEST SUMMARY: 97 passed, 0 failed**. New matched-trial assertions for the three callable arms, equal initial schema, frozen-baseline isolation, and independent world instances appear as PASS lines. Run #20 for the runner-only commit was still in progress at the latest query; Run #21 covers the runner plus test changes. This is a code/test result only; later documentation commits were not independently tested. No failures occurred in Run #21, so no fix/retry was needed.


## Resolver-facing trial boundary (2026-12-19)

Added `MatchedTrialRunner.run_blind(baseline, resolver, public_contexts)`. The resolver receives only (1) a cloned world's snapshot and (2) one public context. It does not receive the arm label or evaluator answer key as function arguments. The runner applies the returned proposal using the existing structural/revision/value validation and records a result snapshot per arm.

This reduces accidental data leakage through the normal call signature, but it is not a sandbox: a Callable can capture variables or access ambient process capabilities. Public contexts remain caller-authored. A future untrusted resolver requires a process boundary or a constrained declarative protocol with no shared-memory access.

The API intentionally does not infer the correct causal relation. It only makes the evaluation interface more inspectable. CI for commits `0f1c423` and `20147de` is pending; Run #21 (97/0) predates these changes.


## 2026-12-19 — Public-context contract correction

### Finding
Review of `run_blind()` showed that the previous test only checked that its particular fixture omitted `arm`, `expected_outcome`, and `answer_key`. The implementation forwarded arbitrary caller-supplied context fields unchanged. Therefore the earlier wording that the runner excluded evaluator fields was too strong: it had no enforcement.

### Change
The resolver-facing context is now allowlisted to exactly:
- `observations`: Dictionary
- `available_primitives`: Array
- `budget`: optional integer

Unknown top-level fields are rejected before invoking the resolver. This is intended to prevent common accidental leakage through the ordinary API contract.

### Limitations
This does not prevent evaluator information from being encoded semantically inside `observations`, does not constrain values inside `available_primitives`, and does not prevent a GDScript Callable closure from capturing external state. It is not a process sandbox or adversarial security boundary. A future genuinely untrusted resolver needs process isolation and a versioned, serialized DTO.

### Verification
Run #23 (commit `20147de`) is verified at 107 passed / 0 failed, but predates this correction. Run #24 (commit `1d79b6d`) was started by the code/test changes and remained in progress when this note was written. No result is claimed until its job log is inspected.


## Allowlist implementation CI correction (2026-12-19)

Run #24 (commit `1d79b6d`) failed in Domain Tests with **98 passed / 1 failed**. Project Import and Main Scene Smoke Test succeeded. The implementation had switched to the allowlisted context envelope, but the existing deterministic test fixture still used the old direct `target/property/value` top-level fields; the runner correctly rejected that fixture. Updated the fixture to place data under `observations` and declare `available_primitives`, and added a negative test for an injected `answer_key`.

[Run #25](https://github.com/airanpaku-commits/main/actions/runs/50431380111), commit `1d0313283069ead9771eb8fe3a2025f59ed65215`, completed successfully. The `test` job and all steps succeeded; decoded log confirms **108 passed, 0 failed**. This verifies the schema contract and rejection test, not semantic non-leakage, causal discovery, or player experience.


## 2026-12-19 — Benchmark trust boundary and replay design

The repository is public. Splitting evaluator answers into a different committed file or publishing a digest does not hide them from a candidate that can read the repository. Digests provide integrity/version pinning only. Accordingly, in-repository evaluation cases must be labelled public regression cases, not blind hold-outs.

A true private evaluation requires (1) public candidate interface and public observations, (2) private evaluator ground truth stored outside this repository, (3) a separately controlled evaluator that scores proposals and replay traces, and (4) no candidate access to evaluator process/files. Current GDScript Callable closures do not satisfy process isolation. The allowlist is a schema guard, not a sandbox.

For public v1, record each episode as an ordered action/observation/result trace that can be replayed deterministically. Keep task success, mechanism prediction on untried interventions, novelty, persistence, action-budget efficiency, and player-value evidence as separate metrics. No aggregate score should disguise a system that wins by luck without learning the mechanism.

See [Discovery Benchmark v1](discovery-benchmark-v1.md). This is a design correction; no private evaluator, scenario runner, or property-only baseline was implemented in this session.



## 2026-12-19 — Deterministic vibration signal substrate (prototype v0)

### Question
Can the Listening Span's first causal mechanism be represented as a small, deterministic, inspectable model before introducing AI or a full physics engine?

### Decision
Add a graph-based vibration signal model as an experimental substrate, not as a physically faithful simulation. The purpose is to test whether an intervention's effect can travel through explicit connections and vary with target properties. It is intentionally small and falsifiable.

### Model semantics
For each node:
- mass (m > 0)
- stiffness (k > 0)
- damping (d geq 0)

Natural frequency:
(f_0 = \sqrt{k/m}/(2\pi))

Target-node response:
(R = 1 / (1 + d + 4((f-f_0)/f_0)^2))

For each directed connection:
- coupling (c \in [0,1])
- transmitted amplitude = incoming amplitude × c × target response

The graph traversal retains the strongest received amplitude and its path per node, with a configurable hop limit. Invalid node/edge parameters and unknown references are rejected.

### Exact changes
- Added `prototypes/exp-001-godot/scripts/vibration_model.gd`.
- Added tests for connected multi-hop transmission, disconnected nodes, attenuation, damping, frequency mismatch, natural-frequency calculation, and invalid input rejection.
- Updated the Godot CI test step to fail if the Godot test process emits `SCRIPT ERROR:` or `ERROR: Failed to load script`. This closes a false-green gap where the test command could report exit success despite script-load errors.

### CI and correction history
- Run #26 (model-only commit) succeeded with the pre-existing 108 tests; it did not include the later test-runner update.
- Runs #27–#30 exposed GDScript parse errors in the new model (method/local-variable name collision, then inferred-type failure). Some earlier runs still printed the old 108-test summary because the dependent test script failed to load and the old runner did not reliably make script-load diagnostics fail the workflow. Those summaries are not evidence that the vibration tests ran.
- Run #32 failed after an invalid attempt to call non-static `can_instantiate()` on the script class. This guard was removed.
- [Run #31](https://github.com/airanpaku-commits/main/actions/runs/50465289598) and [Run #33](https://github.com/airanpaku-commits/main/actions/runs/50465364058) both show **120 passed / 0 failed** in decoded job logs and include the vibration tests.
- [Run #34](https://github.com/airanpaku-commits/main/actions/runs/50465370299), commit `eb3cefc`, completed successfully. Project Import, Main Scene Smoke Test, and Domain Tests succeeded. Decoded log confirms **120 passed / 0 failed**, includes the vibration assertions, and contains no script-load/runtime error markers. The workflow now explicitly fails on those markers.
- Earlier false-green and failed attempts remain part of the history; they are not overwritten.

### Limitations
This is not a physical wave solver. It has no phase, interference, superposition, reflection, continuous time, geometry, or conservation law. Edges are directed and propagation uses a strongest-path approximation. It is currently a standalone model: not connected to the playable scene, not driven by player input, and has no replayable action/observation trace or qualitative audio/visual feedback. It does not establish discoverability, transfer, player-authored affordances, novelty, or fun.

### Next step
Connect a minimal player action to the model and record a deterministic action → observation → result trace. Add matched intervention cases that differ in one factor (connection, damping, frequency) and a hold-out arrangement. Do not add more object types or an AI resolver until the same discovered relationship can be predicted and transferred in an unfamiliar arrangement.


## Replayable player-action trace adapter (2026-12-19)

Added `VibrationExperiment.perform_strike()` as a narrow adapter between one abstract strike action and `VibrationModel.propagate()`. It returns a two-event trace: the action, then a sorted list of qualitative node observations. Numerical model outputs remain available separately for evaluator inspection. This separation allows later tests to hide exact amplitudes from players while retaining exact values for analysis.

This is not yet a playable input path or persistent event store. The threshold and intensity categories are authored observation policy; they must be varied in future tests to ensure the apparent discovery is not an artifact of the display thresholds. The adapter currently represents a single instantaneous strike, not temporal vibration or sound propagation.


## Playable vibration input path (2026-12-19)

### Question
Can the deterministic strike adapter be connected to an actual player-controlled input without introducing AI or changing the causal model?

### Implementation
The main scene now builds a vibration experiment panel at runtime. The player can trigger a strike and vary its input frequency from 0.5 to 4.0 model units. The panel calls `VibrationExperiment.perform_strike()` with the authored four-node directed graph, fixed strike amplitude, and fixed detection threshold. It renders qualitative labels for each node and appends the ordered trace to a session-local in-memory list.

### Rationale
This is a smaller and more discriminating step than adding more objects, a full wave solver, or an AI resolver. It exposes one controllable intervention and its observable consequences so later experiments can test prediction and counterexamples. Frequency variation should make the relation inspectable without exposing exact internal amplitudes as player feedback.

### Verification
[GitHub Actions Run #38](https://github.com/airanpaku-commits/main/actions/runs/50475944704), code commit `d009c0ed8c3ee4464909553310912315048c051d`, completed successfully. Job `test`, Project Import, Main Scene Smoke Test, and Domain Tests all completed successfully. The decoded log confirms **130 passed, 0 failed**. The workflow's smoke test launches the main scene headlessly for three seconds; it is not a GUI interaction or visual-layout test.

### Limitations and negative evidence
- No human has playtested this panel in this session.
- The node graph, edge connectivity, coupling, strike amplitude, and detection threshold remain authored constants.
- Only input frequency is player-adjustable; this does not yet let the player create or modify an affordance.
- The trace list is in memory only; it is not saved to disk and cannot yet be replayed.
- The model remains a directed strongest-path signal approximation without phase, interference, reflection, continuous-time motion, or sound synthesis.
- Qualitative labels can conceal threshold artifacts; the threshold and mapping need sensitivity tests.
- Scene startup in CI does not establish that the interface is legible, accessible, or enjoyable.

### Next step
Add a controlled prediction step before each strike and a comparison view showing the player's prediction versus observed qualitative outcomes. Then add one player-controlled connection intervention, with a resettable baseline and trace capture, to test whether the player can infer the effect of connectivity rather than merely tune frequency.


## Prediction and topology intervention (2026-12-19)

The panel now collects qualitative forecasts for the cable, hanging weight and isolated panel before a strike. It compares these forecasts with the observed categories and records forecasts, comparison rows and the topology state in the session trace. A single cable-to-weight edge can be toggled and reset to baseline.

This measures forecast agreement only. It does not establish causal understanding: a player can guess or memorize the one known graph, and the absent-node-as-no-response convention is an evaluator choice. The edge toggle is a constrained authored intervention, not free construction. A hold-out topology and human playtest are still required.

Research context: a 2026 systematic review of 79 game-agency papers reports inconsistent definitions and limited validated game-specific scales, supporting separate reporting of behavioral traces and subjective player experience: https://hcirxiv.org/2026.pacm-chiplay.34/.

## 用語の基準
研究・設計・実装・評価で使う日本語・英語の標準用語と概念の区別は [用語辞書](../../docs/glossary.md) に従う。特に「事前予測」「観測」「モデル結果」「因果発見」「転移」「行動可能性」は区別して使用する。


## 行動可能性拡張の評価設計（2026-12-19）

### 問い
因果関係を理解した結果、プレイヤーが以前には実行できなかった行動や、自分で設定した目標を実行できるようになったか。

### 記録するデータ
- 発見前後の世界状態から到達可能な行動・状態・目標の集合
- プレイヤーが事前予測し、実際に試し、結果を観察した行動
- 発見した関係を使った未経験配置への転移
- プレイヤー自身が定義した目標とその達成可否
- その行動が可能になった理由についてのプレイヤー説明
- 好奇心、主体感、楽しさに関する人間評価

### 判定上の注意
到達可能な候補数だけでは評価しない。意味のない状態分岐や、プレイヤーが理解していない偶然の成功も件数を増やせるため、(1)機械的に可能、(2)プレイヤーが予測・説明できる、(3)別条件で再現できる、(4)プレイヤーが価値を感じる、を分離する。行動可能性の集合は評価者が定義した操作空間に依存するため、その定義と未収録の行動も記録する。

### 現状と次のゲート
現在のThe Listening Spanではグラフと一つの接続トグルが事前定義されており、プレイヤーによる構造創出はできない。次は、固定目標の達成だけでなく、発見した伝播関係を使ってプレイヤーが自分で設定した異なる目標を成立させられるかを観察する。これは設計案であり、実装・プレイテスト済みではない。

研究上の背景と限界は[Player-authored affordances and causal transfer](../../research/player-authored-affordances-and-causal-transfer.md)を参照。


## Player-authored goal experiment gate (2026-12-19)

The proposed [player-authored goal protocol](player-authored-goal-protocol.md) separates six evidence categories: goal authorship, mechanical reachability, player execution, causal explanation, hold-out transfer, and subjective player value. These must not be collapsed into a single success score.

The current prototype is not ready to run the protocol. It has no player goal capture, only one authored topology toggle, no participant-trial persistence, and no evaluator-only expected-outcome store. The next implementation should be limited to free-text goal capture and snapshot-bound trace persistence only after confirming that at least two distinct goals can be evaluated using the existing generic action vocabulary. If that cannot be shown, record the limitation rather than adding goal-specific recipes or AI-generated mechanics.


## Current capability audit — 2026-12-19

The [current capability audit](current-capability-audit.md) tested the existing action vocabulary against candidate player-authored goals. The current single cable-to-weight edge toggle supports a goal and its inverse, but those are not materially different uses; selective routing to another target and reusable multi-purpose routing are not expressible. This is a negative feasibility result. Do not add free-text goal capture as if it creates capability. The next candidate is a generic connect/disconnect operation over compatible exposed nodes, but only after specifying edge identity, compatibility, capacity, and counterfactual tests. Do not add target-specific rules or direct player editing of hidden response parameters.


## Generic topology operation design gate (2026-12-20)

The [generic topology operation specification](generic-topology-operation-spec.md) defines the next candidate capability without implementing it. The proposed player vocabulary is limited to directed `connect(source_node_id, target_node_id)` and `disconnect(edge_id)`. Edges have stable graph-owned identities; generic port compatibility and uniform incoming/outgoing capacity constraints apply. The operations cannot edit hidden physical parameters or goal outcomes.

The scripted fixture uses one source and three compatible receivers. Goal 1 requires S→A; Goal 2 requires S→A and S→C while B remains silent. Both must be achieved by the same generic operations and propagation law. Tests must include edge-removal counterfactuals, unrelated-target negative controls, stable identity, and invalid-operation atomicity.

This remains a specification, not an implementation or evidence of novelty. Capacity 2 is provisional. A graph editor alone is not a new player experience.

## Generic topology graph implementation (2026-12-20)

Added `TopologyGraph` in `prototypes/exp-001-godot/scripts/topology_graph.gd`. It is deliberately separate from `VibrationModel`: the graph manages only node/edge identity and generic constraints, while the existing propagation model consumes its directed edges. Player operations cannot set coupling or any response parameter.

Contract:
- Node definitions expose a port type; compatibility is exact type equality.
- Successful connections receive monotonically increasing graph-owned IDs (`edge-000001`, ...).
- Uniform incoming and outgoing capacities are both 2.
- Self-connections, duplicate directed edges, missing nodes/port types, incompatible types, capacity overflow, and unknown edge IDs are rejected.
- Rejected operations do not change graph edges or revision.
- Successful connect/disconnect increments revision; snapshots deep-copy graph data.

The test runner adds deterministic validation tests and a two-goal fixture. Goal 1 routes S→A only; Goal 2 routes S→A and S→C. Both use the same operation implementation and vibration propagation law. Tests also include an unrelated B-only negative control and edge-removal counterfactuals.

Status: source and tests are covered by [Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814). The job and all test steps succeeded; decoded log confirms 160 passed / 0 failed. Later Markdown-only commits are not covered by this run. The graph is not connected to the playable scene; scripted reachability is not evidence of player authorship, discovery, transfer, or enjoyment.


## Diegetic topology interaction design gate (2026-12-20)

The isolated `TopologyGraph` must not be exposed as a node/edge editor in the player-facing experience. The current candidate is a thin interaction adapter: pick up a loose cable end, release it on an in-world contact surface, and physically pull it away to disconnect. The adapter resolves the contacted object to stable internal node/edge IDs and delegates all compatibility, capacity, duplicate, and identity checks to `TopologyGraph`.

The adapter must not contain object-name or goal-name branches, change vibration parameters, or author per-target outcomes. Rejected attempts leave topology unchanged and produce generic world-consistent feedback. A spatial presentation is required because the current main scene is a Control-based panel.

Before human testing, interaction-level tests must cover pickup-without-mutation, valid attachment, incompatible attachment, exact-edge detachment, duplicate attempts, stable unrelated edges, hidden-parameter immutability, and deterministic replay. A formative cue-only vs explicit-instruction pilot should measure explanation and held-out transfer separately from task success. This is a design proposal only; no scene/controller or human test is implemented.



## Physical topology reciprocity correction (2026-12-20)

A source review found a mismatch before player-facing integration: `TopologyGraph` stores directed edges and `VibrationModel` propagates only from `from` to `to`, but the proposed in-world object is an ordinary passive cable with no directional mechanism. This is not a valid physical assumption to hide in the interaction controller.

The [reciprocity audit](reciprocity-audit.md) supersedes the earlier directed physical-cable mapping. Before spatial interaction work, represent one physical attachment as one undirected edge with one stable identity and symmetric graph traversal. Keep non-reciprocal behavior as a later explicit component model, not as an accidental property of edge ordering.

This is a design correction only. The existing directed graph and its CI tests remain intact until the replacement contract and regression tests are ready. The prior 160-test run does not validate reciprocity.


## Undirected physical connection implementation (2026-12-20)

The earlier directed-edge contract is superseded for the passive-cable experiment. TopologyGraph now stores one physical attachment as one undirected edge with endpoints `a` and `b`, one stable ID and one coupling value. Reversing endpoint order is a duplicate; endpoint capacity counts incident physical connections.

VibrationModel traverses `a/b` physical edges symmetrically. Legacy `from/to` input remains supported for directed-routing fixtures only; the physical topology API does not create directed edges. Regression assertions cover reverse-source propagation, reversed duplicate attachment, stable single identity, endpoint capacity and disconnection in both directions. Existing two-goal fixtures use undirected edges.

Code commits: `00e689a`, `8bc3be1`, `7a2d21a`. Run #56 (ID 50529514075) was in progress at the time of this record; no successful test count is claimed. See Session 28. This remains a graph-level approximation, not a full mechanical wave or transfer-function model.


### Run #56 failure and fix
Run #56 failed (137 passed / 7 failed). The root cause was a GDScript parse error: Dictionary.has() expressions needed explicit `bool` typing. Cascading “propagate not found” errors followed because VibrationModel failed to load. A separate test-fixture error expected an endpoint to reject its second connection even though capacity is 2. Commits `9fd703e` and `cb3dfd1` explicitly type the flags and test the boundary correctly. Run #59 is queued; its outcome is not yet known.


### Reciprocity regression diagnosis (2026-12-20)

Run #61's decoded log showed that the two reverse-source failures were caused by a malformed test fixture, not yet evidence of an algorithm defect: the graph contained both A-B and A-C, while the vibration node dictionary contained only A and B. VibrationModel correctly rejected the graph because one endpoint was unknown. The test now removes the A-C capacity-test edge before invoking propagation, and the temporary diagnostic print has been removed. Commits: `d6d9417`, `7edde9f`. Run #61 remains failed (166 passed / 2 failed); the focused correction is pending a new CI result. See [Session 28](../../devlog/2026-12-20-session-28.md).

## Runtime integration correction — 2026-12-20

Source inspection after Run #63 exposed a gap between the domain tests and the actual player-facing scene: `TopologyGraph` had been converted to undirected physical edges, but `main.gd` still built `VIBRATION_EDGES` as legacy directed `from/to` dictionaries. The reciprocal tests therefore validated the graph/model contract but did not validate the scene's live data path.

Decision: the main scene must obtain its vibration edges from a persistent `TopologyGraph` instance. The existing cable toggle now calls `disconnect_edge(edge_id)` / `connect_nodes(...)`, then passes `snapshot().edges` to `VibrationExperiment`. Scene integration tests inspect the instantiated main scene, verify only `{a,b}` physical edges are passed, toggle the attachment off/on, and check that a reconnected edge receives a new identity.

This closes a real integration gap, but does not yet implement spatial endpoints, player drag/attach interaction, dynamic object placement, or player-created goals. The current button is still a developer-authored toggle. It is not evidence of a new player experience.


### Coupling compatibility
The live scene passes the previous 0.8 coupling explicitly to `TopologyGraph.connect_nodes()`. The graph validates coupling in [0,1]; its default remains 1.0 for callers that do not specify a value. This avoids accidentally changing the Listening Span's prior attenuation while migrating from directed literals to physical graph edges.


### Runtime integration verification — 2026-12-20
The main scene now uses the physical graph contract rather than directed literal edges. Run #69 for commit `5a3e3ad` completed successfully with Godot 4.4.1 and **174 passed / 0 failed**, confirmed in the decoded job log; all workflow steps succeeded. This includes scene instantiation, physical-edge shape, disconnect/reconnect, fresh edge identity and preservation of the prior 0.8 coupling. Later documentation-only commits are not covered by Run #69. The main scene still uses a pre-authored toggle; player-selected spatial endpoints are the next interaction design gate.


## Runtime coupling preservation — 2026-12-20

A focused audit found that reconnect and reset omitted the explicit 0.8 coupling argument and silently used `TopologyGraph.DEFAULT_COUPLING = 1.0`. The main scene now uses one named coupling constant for initial connections, reconnect and reset. Scene tests check both reconnect and reset. Commits `12c4bdf` and `5a74a52`. CI Runs #72/#73 were in progress when recorded; do not claim these changes passed until their job logs confirm it. See [Session 30](../../devlog/2026-12-20-session-30.md).


### CI failures and syntax correction — 2026-12-20
Runs #72 and #73 both failed with **167 passed / 2 failed**. Decoded logs identify a GDScript parse error in `main.gd`: the scripted insertion of the named coupling constant accidentally removed the opening brace from the `NODE_LABELS` dictionary. The two scene assertions then failed because the main scene script did not load. Corrected in `d86e400`. Run #75 for that correction had passed Project Import and Main Scene Smoke Test; Domain Tests were still running at the latest check. No final result is claimed. Run #74 targets the preceding malformed commit and was still running.


### Coupling transition fix — verified (2026-12-20)
The reconnect/reset coupling regression was fixed by passing the same named 0.8 scene constant through all edge creation paths. The first patch had a missing brace in `NODE_LABELS`, causing Runs #72–#74 to fail with **167 passed / 2 failed**; the decoded logs identified the parse error. Commit `d86e400` corrected it. Run #75 for that code/test commit completed successfully: Godot 4.4.1, all workflow steps succeeded, **176 passed / 0 failed**. Run #76 targets a later documentation-only commit and was queued at the latest check. See [Session 30](../../devlog/2026-12-20-session-30.md).


### Follow-up CI status — 2026-12-20
Run #76 for commit `1324fd4` completed successfully with Godot 4.4.1 and **176 passed / 0 failed** in the decoded job log; all workflow steps succeeded. It includes the coupling fix and earlier design/documentation updates, but not this later documentation revision. Repository-wide latest is Run #77 for `dfd62a4`, queued at the latest check. No result is claimed for #77.


### Final verification — 2026-12-20
Run #77 (ID 50548244899), commit `dfd62a4`, completed successfully. The job and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **176 passed / 0 failed**. It includes the coupling regression correction and prototype README/design updates. Current HEAD `a532dce` adds only devlog, technical-design and root README records after this run; no runtime code or prototype files changed after the verified run.


## Port identity gate for spatial interaction (2026-12-20)

Source review found that the spatial design selects individual cable ends/contact surfaces, but TopologyGraph currently connects whole node IDs and enforces a node-wide degree limit. This cannot state which cable end is occupied. Tracking occupancy in the UI/controller would duplicate compatibility and capacity rules and make the supposed generic operation split across layers.

Before spatial UI implementation, specify stable component-owned port IDs and make external physical connections join port IDs. Model cable-internal transmission separately from external attachment. Define port compatibility/capacity, connection identity, snapshots, and migration of existing node-level tests. The controller should translate pointer/touch events into port IDs only. This is a design gate; no code or tests changed. See [Session 31](../../devlog/2026-12-20-session-31.md).

## Port-level topology proposal (2026-12-20)

See [port-level topology contract](port-level-topology-contract.md). Components own stable ports and internal transfer links; player-created attachments join explicit port references. Capacity is per port, duplicate detection is endpoint-order independent, and detachment uses one graph-owned connection ID. A tested projection is required before feeding this representation into the existing node-level vibration model. This is a proposal only; no runtime or tests changed. Preserve the current 0.8 coupling through migration.


## Port topology implementation spike — 2026-12-20

An isolated `PortTopologyGraph` now implements component registration, component-owned port declarations/internal links, external port attachments, per-port capacity, exact-class symmetric compatibility, unordered duplicate rejection, stable attachment IDs, exact detach, deep snapshots and a topology-only projection. The projection uses collision-safe JSON-encoded [component_id, port_id] identities. It deliberately does not pretend to be ready for `VibrationModel`: a follow-on adapter must add explicit mass/stiffness/damping node records and map both internal and external links without silently changing the legacy node-level schema.

Tests were added but remain CI-unverified until a workflow run checks out the test-runner commit. Run #82 was observed in progress for an earlier commit and is not coverage of those tests. No player-facing scene migration or spatial interaction has occurred. See [Session 33](../../devlog/2026-12-20-session-33.md).


### CI failure diagnosis and correction — Session 33 (2026-12-20)
- Run #82 (ID 50565449515) failed: **193 passed / 2 failed**. Decoded log showed the projection-key assertion still expected delimiter-based IDs after the implementation changed to JSON-encoded component/port pairs; the detach test also expected 2 projected edges although the fixture correctly retained one internal link plus two external attachments after removing only the source attachment (3 edges total).
- Run #83 (ID 50565455303) included the collision-safe vertex-key expectation and failed **194 passed / 1 failed**. Its only remaining failure was the incorrect edge-count expectation.
- Corrected the assertion to 3 in commit `14d06a7`. Run #85 (ID 50565522797) was queued and then observed in progress at Verify project import; no result or count is claimed yet.
- The failures were test-expectation errors, not evidence that the graph operation itself failed. The corrected run must confirm this; inspect its job and decoded log before treating the spike as validated.


### Port topology CI correction — verified (2026-12-20)
- Run #85 (ID 50565522797), associated with test correction commit `14d06a7`, completed successfully. Job `test` and all steps (Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, cleanup) completed successfully.
- Decoded job log confirms Godot 4.4.1 and **195 passed / 0 failed**. The log contains the port-level regression suite and the corrected edge-count assertion. [Run #85](https://github.com/airanpaku-commits/main/actions/runs/50565522797).
- This verifies the port graph and tests as of `14d06a7`. Subsequent documentation-only commits are not covered by Run #85. No claim is made that the current documentation HEAD has a separate CI run.


## Port projection adapter — 2026-12-20

The port topology spike now has a separate PortVibrationAdapter boundary. Its input is a topology projection plus explicit physical node records keyed by the projected component/port identity. Its output is the legacy VibrationModel schema: physical node dictionaries and undirected edge dictionaries with stable IDs and coupling. The adapter rejects missing/extra node records, malformed physical values, invalid endpoints, duplicate IDs and out-of-range coupling.

This separation is deliberate: topology must not invent mechanical parameters, and the player-facing interaction layer must not own physical validation. The test fixture covers the complete cable path in both directions and removal of either external connection. The model is still a simplified strongest-path signal propagation model; fixture parameters are not measured material properties. Test commit: 464cd6b; CI outcome pending direct job-log verification.

## CI verification — 2026-12-20

- [GitHub Actions Run #89](https://github.com/airanpaku-commits/main/actions/runs/50570102154), for test commit 464cd6b9c5f9fba7f8bc2738973b61df67162983, completed successfully.
- Job test and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all completed successfully.
- Decoded job log confirms Godot 4.4.1 and **210 passed / 0 failed**. This includes the adapter integration/counterfactual tests.
- Run #90 for a later prototype README documentation commit was queued at the time of inspection; it is not needed to validate the adapter code and must not be described as complete.

## 2026-12-20 — Reject non-finite physical inputs

A source audit found that numeric type checks and ordinary range comparisons did not reject IEEE NaN or infinity. Comparisons against NaN are false, so malformed fixture/runtime values could evade positive-mass, stiffness and coupling checks. The adapter now requires finite mass, stiffness, damping and coupling; the vibration model requires finite input amplitude/frequency, node values and edge coupling. Regression tests cover NaN and infinity. This is input integrity, not improved physical fidelity. The previous verified baseline is Run #89 (210 passed / 0 failed, Godot 4.4.1, commit 464cd6b); it predates this change. New CI is pending. The model remains an uncalibrated signal approximation; next is a parameter-sensitivity audit, not an AI integration.

## Model semantics audit — frequency response (Session 35)

A separate research check found that the current response function is not the standard frequency-response magnitude of a forced mass-spring-damper oscillator. The repository currently uses R = 1 / (1 + d + 4 r^2), where r is relative detuning. Standard SDOF displacement response normalized by static deflection is |H| = 1 / sqrt((1 - q^2)^2 + (2 ζ q)^2), with q = ω/ω_n and ζ = c/(2√(mk)); the complex transfer function also carries phase. See MIT OpenCourseWare Recitation 10 (https://ocw.mit.edu/courses/2-003sc-engineering-dynamics-fall-2011/e2815ee7e1e2ab35a895bbfcc5745de9_MIT2_003SCF11_rec10note1.pdf), Engineering LibreTexts (https://eng.libretexts.org/Bookshelves/Electrical_Engineering/Signal_Processing_and_Modeling/Introduction_to_Linear_Time-Invariant_Dynamic_Systems_for_Students_of_Engineering_%28Hallauer%29/10%3A_Second_Order_Systems/10.03%3A_Frequency_Response_of_Mass-Damper-Spring_Systems), and TU Delft lecture notes (https://ocw.tudelft.nl/wp-content/uploads/P-L-3_Mechanics.pdf).

Decision: do not silently replace the current equation in this run. The existing model is explicitly a deterministic game-signal approximation, and its edge traversal treats responses as attenuation. A physically normalized displacement transfer function can exceed 1 near resonance and needs an explicit input/output quantity, units, phase and energy/normalization contract. Replacing the equation without resolving those semantics would make the prototype appear more physical while remaining conceptually inconsistent. Keep the current model labelled as heuristic; next define whether it represents force-to-displacement, normalized response, or a purely game-facing signal score, then create a separate calibrated model only if that distinction serves player prediction and discovery.

## CI verification — Session 35 (2026-12-20)

[GitHub Actions Run #94](https://github.com/airanpaku-commits/main/actions/runs/50575566815), test commit a5a48dd, completed successfully. Job test and Checkout, Install Godot, Verify project import, Smoke test main scene and Run domain tests all completed successfully. Decoded job log confirms Godot 4.4.1 and **216 passed / 0 failed**. The log includes the new NaN/infinity regression assertions. This verifies the code/test commit, not later documentation commits. Run #91 (https://github.com/airanpaku-commits/main/actions/runs/50570190976), commit 6d56006, also completed success with 210 passed / 0 failed; it predates Session 35.

## Parameter identifiability gate — 2026-12-20

The current vibration heuristic is structurally non-identifiable: mass and stiffness enter only through k/m; at resonance coupling and damping can compensate; and the struck source node's parameters are not applied on the first hop. See [Vibration parameter identifiability audit](vibration-parameter-identifiability-audit.md). Do not present the current qualitative output as unique identification of hidden material parameters. The player-facing target should be prediction of observable consequences under interventions. The regression test for these equivalences was added in commit `ed9a2c8`; CI is pending direct verification. This does not justify replacing the heuristic with an SDOF solver until units, input/output quantities, phase and boundary conditions are defined.



## 2026-12-20 — Player prediction evaluation gate

The vibration model has documented structural parameter non-identifiability (see [audit](vibration-parameter-identifiability-audit.md)). Therefore the player-facing learning target must not be unique identification of hidden physical parameters. The candidate target is forecasting observable receiver responses under interventions.

Before adding AI or replacing the heuristic model, implement a replayable trial harness that:
- freezes and clones an identical baseline for matched variants;
- changes exactly one intervention variable per treatment/control pair;
- captures receiver-level qualitative probability forecasts and confidence before outcome disclosure;
- records actual observations and computes a proper forecast score (e.g. Brier score);
- includes a negative-control intervention and a hold-out topology for transfer;
- separates simulation prediction metrics from human agency, exploration and enjoyment measures.

CausalGame (ICML 2026) motivates active experiment design under confounding/noise (https://proceedings.mlr.press/v306/chen26l.html). The interactive calibration study (2024) motivates measuring confidence calibration rather than accuracy alone (https://ideas.repec.org/a/wly/fufsci/v6y2024i2ne177.html). These are design inputs, not evidence about this prototype. No harness or human study has yet been implemented.


## Session 38 — passive player-session trace boundary (2026-12-20)

The player experiment now has a separate [session event trace contract](session-event-trace-contract.md). Implement a small passive recorder, not full event sourcing. The game remains authoritative for state; the recorder observes events and must not mutate world/topology/physics state, prompt the player, or expose evaluator-only data.

Required ordering: raw action attempt → accepted/rejected resolution → exposed observation. Participant-authored hypotheses/goals are optional and should be captured only when volunteered or at a phase boundary. Forecasts are immutable and must be committed before their linked outcome is revealed. Sequence numbers, not wall-clock timestamps, define event order. Payloads must be deep-copied on append and retrieval.

The evaluator's ground truth, hidden topology and treatment/scoring metadata must be kept separate from player-visible session records. No external telemetry or identity data is required. A local export/deletion path and consent materials are prerequisites to human testing.

Do not convert the whole WorldState into an event-sourced aggregate: Microsoft’s architecture guidance explicitly warns that the pattern adds complexity and is not justified for most systems. The narrow recorder gives the experiment the required trace integrity without turning architecture into the research outcome: https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing.

Next code gate: pure `SessionEventRecorder` with tests for monotonic sequence, invalid append atomicity, deep-copy isolation, attempt/resolution separation, forecast/outcome ordering, evaluator separation, serialization round-trip and deterministic replay. This remains design-only; no human study or novel experience evidence exists.


## Session trace recorder implementation (2026-12-20)

The passive trace contract now has a pure GDScript implementation. The recorder owns sequence allocation and validates event type/payload shape, monotonic elapsed time, attempt-resolution references, phase restrictions, forecast/outcome ordering and matching target sets. Payloads and retrieved events are recursively copied. JSON restoration replays the serialized events through the same validation path rather than trusting the serialized envelope.

Rejected alternatives remain full WorldState event sourcing and debug-string logging. The recorder is deliberately not connected to the scene. It has no disk I/O, consent, export/deletion workflow or human-study approval. CI for the implementation/test commit is not yet verified; do not infer success from prior runs.


### Recorder CI failure correction — Session 39 (2026-12-20)

Runs #100 (`50601573303`) and #101 (`50601591629`) failed at 221 passed / 1 failed. Their decoded logs identify a GDScript return-type mismatch: `get_events() -> Array[Dictionary]` returned the generic Array from the recursive copier. The failed assertion and subsequent out-of-bounds access were consequences of this script error. Corrected by constructing a typed result array and deep-copying each event into it (commit `636a7c7`). The fix commit's workflow lookup had not returned a run at documentation time; do not claim it passes until a new job log confirms it.


Run #103 (`50601657606`) verified that the typed-array return error was removed, but Domain Tests still failed: **235 passed / 1 failed**. The sole failure is the recorder JSON round-trip assertion. A conditional diagnostic print was added in `04a6aae` to expose load errors and expected/actual structures on the next run. This is not a correction; serialization compatibility remains unresolved.


Run #104's diagnostic output showed that JSON restoration failed because `initial_world_revision` was parsed as a floating-point Variant and strict integer type validation rejected it. Corrected by validating finite integral numeric values and normalizing integer-valued event fields to int before replaying events (commit `954a064`). CI remains pending; the failure is retained as a regression finding.


### Session 39 — Recorder verification (2026-12-20)

Run #105 (ID `50601762580`) for commit `954a064f9673c7c650e419aeda7ba5eaaecc1f4f` completed successfully. Job `test` and all workflow steps succeeded. The decoded job log confirms Godot 4.4.1 and **236 passed / 0 failed**, including the JSON round-trip regression. Earlier #100/#101/#103/#104 failures remain preserved in the Session 39 devlog. This verifies a pure recorder, not scene integration or any player-experience claim.

Next gate: local-only consent/storage boundary with explicit save, export and deletion, plus strict separation of evaluator-only records. Test atomicity and data leakage before connecting the recorder to the scene. Human testing remains blocked until consent and deletion are usable.


## Session 40 — consent-first trace persistence boundary (2026-12-20)

The `SessionEventRecorder` remains memory-only and scene-independent. Persistence must be a separate adapter: opt-in before recording, explicit save after the session, separate export, and explicit deletion. The player trace contains no evaluator answer key or treatment metadata. A second local file is not a security boundary; evaluator data stays outside the player runtime and participant export.

Use `user://` for persistent app data. Stage a same-directory temporary file, validate it by reopening and restoring into a fresh recorder, then replace the prior file with a checked rename. This is a staged-replacement design, not a universal crash-atomicity guarantee. Preserve the prior valid file on failure. Inject filesystem operations to test open/write/flush/read/parse/rename/delete failures. Do not add FileAccess to the recorder itself.

See [Session Trace Storage Contract](session-trace-storage-contract.md) for lifecycle, invariants, alternatives, platform caveats and test plan. This is design-only; no storage code or tests have been added. Run #106 verifies the previous docs commit (236/0); this new design commit requires its own CI check.


## Session 41 — consent-first trace store

Implemented SessionTraceStore and LocalTraceFileSystem as a separate persistence boundary around SessionEventRecorder. The store requires explicit consent for save, stages and round-trip-validates JSON through a fresh recorder, limits trace size, rejects unsafe session IDs, and protects the previous save through a backup-assisted rename/restore sequence. It does not write during event capture.

Run #110 (test commit 1cab0d3) completed successfully; the decoded Godot 4.4.1 job log confirms **246 passed / 0 failed**, including ten new storage assertions. This validates the injected in-memory filesystem tests, not cross-platform crash atomicity. Export, delete, real-device validation and consent UI remain open.


## Session 42 — trace lifecycle completion gate (2026-12-20)

Session 41 implemented consent-gated persistence, not end-to-end recording consent. A caller can still create a SessionEventRecorder and append events before persistence consent is ever requested. Do not conflate these permissions.

The next boundary is a lifecycle coordinator that gates recorder creation/event capture on recording consent, plus explicit export and delete operations in SessionTraceStore. Export should return validated participant-only JSON; desktop file-dialog and browser-download behavior belong in platform-specific adapters. Delete must attempt removal of final, temporary and backup paths and verify absence before returning success. It must not claim secure erasure. Evaluator-only records remain outside the player store.

Run #111 (https://github.com/airanpaku-commits/main/actions/runs/50619015595) verifies commit 1252ca44a4fe159b40ae567ab8af759f8c11a594: Godot 4.4.1, 246 passed / 0 failed, confirmed in decoded job log. This is the existing storage baseline only; export/delete and lifecycle gating have no tests yet. See [Session 42 devlog](../../devlog/2026-12-20-session-42.md) and [storage contract](session-trace-storage-contract.md).


## Session 43 — trace lifecycle implementation status (2026-12-20)

A minimal recording-consent coordinator now gates recorder creation and event capture before persistence. It does not provide revocation UX, secure isolation from callers, persistence consent, export, or deletion. The completion path deliberately returns the participant recorder to the separately consented store boundary. Test integration was committed, but no Actions run was returned for that commit at inspection; no pass claim is made. See the Session 43 devlog and session-trace-storage-contract for exact behavior and limits.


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


## Trace discovery implementation — Session 48 (2026-12-21)

### Question and hypothesis
Can participants find saved traces without trusting filenames or exposing raw/evaluator-only payloads? Direct-child enumeration, bounded candidate counts and bytes, and full schema validation should allow an honest metadata-only overview.

### Exact changes
- LocalTraceFileSystem.list_files(directory) enumerates files incrementally and stops after observing more than 500 file entries; it reports truncation rather than returning a silently incomplete list.
- file_size(path) reads the file length without loading its contents.
- SessionTraceStore.list_traces() refuses failed/truncated listings, accepts only valid session-ID plus exact .json names, checks the 1 MiB per-record limit, validates with SessionEventRecorder.load_json(), and returns only session ID, phase, event count and duration.
- load_trace() infers the stored phase when omitted and still validates it against the supported phase set; an explicit phase argument remains an assertion.
- Tests cover empty/mixed directories, multiple phases, deterministic ordering, invalid filenames, temporary/backup/nested files, malformed JSON, oversized and unreadable records, summary minimization, listing failure and entry overflow.

### Alternatives and rationale
Manual ID entry and filename-only trust were rejected because they do not provide a reliable participant-facing overview. Unbounded enumeration and file reads were rejected. UI and platform export work remain deferred until discovery is trustworthy.

### CI and limitations
- Baseline before these code changes: [Run #117](https://github.com/airanpaku-commits/main/actions/runs/50662839490), Godot 4.4.1, 263 passed / 0 failed in decoded job log. This does not test Session 48 code.
- Session 48 implementation CI has not yet been verified. No local Godot runtime was available in this connector-only session.
- Limits: 500 entries × 1 MiB means aggregate bytes could still approach 500 MiB; a smaller total byte budget is a next hardening step. File metadata can change between size check and read (TOCTOU); the read path still checks actual content size after reading, but that check cannot prevent the allocation. This is not a security sandbox.
- No UI, browser/desktop destination, retention, secure erasure, human comprehension study or novel player-experience result is claimed.

### Sources
- Repository code: session_trace_store.gd, local_trace_file_system.gd, session_event_recorder.gd, tests/test_runner.gd.
- Godot archive: https://godotengine.org/download/archive/ (4.8 stable, 2026-12-10).
- Godot release policy: https://docs.godotengine.org/en/stable/about/release_policy.html (4.4 EOL).

### Next step
Verify CI and inspect the decoded log. Then consider an aggregate byte budget before implementing the standalone panel. Keep the panel outside gameplay and return research priority to vibration-parameter sensitivity and player prediction/transfer.


### Session 48 CI correction and verified result
- Runs #121–#124 failed during Domain Tests because GDScript could not infer the type of safe_summary from a conditional expression returning Variant. Project import and main-scene smoke test succeeded; the domain test script failed to load. Decoded logs for #121–#124 show the same parse error, not four independent defects.
- Focused fix: declare safe_summary with explicit type Dictionary in test_runner.gd (commit c96b7a5).
- [Run #125](https://github.com/airanpaku-commits/main/actions/runs/50669649638) completed success for c96b7a5. Checkout, Install Godot, Verify project import, Smoke test main scene and Run domain tests all succeeded. Decoded log confirms Godot 4.4.1 and TEST SUMMARY: 274 passed, 0 failed. New assertions for empty discovery, multi-phase records, deterministic order, invalid candidate diagnostics, metadata-only summaries, listing failure and 500-entry overflow appear as PASS lines.
- This verifies the implementation code/test commit c96b7a5. Later documentation-only commit in this update is not covered by Run #125.


## Session 51 — Prediction/transfer experiment gate

Trace Vault feature expansion is paused because it is instrumentation rather than evidence of the target experience. Proposed next experiment: use a reproducible source–cable–receiver fixture with explicitly frozen mass, stiffness, damping and coupling values; elicit a participant's own goal and pre-outcome prediction; permit one topology intervention; elicit a second prediction; execute the deterministic model; then repeat on a structurally different hold-out topology. Capture goal provenance, receiver prediction accuracy, confidence calibration, intervention choice, time-to-first-valid-prediction, transfer accuracy and causal explanation. Include a no-AI baseline. Do not claim transfer or enjoyment from automated unit tests. Before implementing, inspect the actual VibrationModel response semantics and freeze concrete fixture values; do not invent material-derived parameters.

Run #128 (test commit 1ad885f) remained in progress at Session 51. Job steps through main-scene smoke test succeeded, but Domain Tests remained in progress. The log retrieval returned repeated unreadable characters and no summary. Run #127's 274 passed / 0 failed predates the aggregate-overflow regression test. No result is claimed. See [Session 51 devlog](../../devlog/2026-12-21-session-51.md).

## Session 52 — Forecast commitment validity

Prediction accuracy requires a fixed target set and an explicit pre-outcome forecast for every target. The previous UI initialized each selector to “反応なし”, making an untouched control indistinguishable from a deliberate negative forecast. The revised UI adds “未予測” and blocks the strike until all three declared targets have a non-default choice. The validator enforces exact target coverage. This does not prove a thoughtful forecast; random selection remains possible, confidence is not captured, and SessionEventRecorder is not yet wired to this UI.


## Session 53 — Forecast data integrity and model claim boundary

The current UI records categorical player forecasts, while SessionEventRecorder v1 accepts only numeric probabilities. Do not map categories to arbitrary probabilities. Design a backward-compatible, versioned forecast representation with an explicit kind (categorical vs probability) and separately stored self-reported ordinal confidence; do not call ordinal confidence statistical calibration. The actual VibrationModel is a maximum-path-amplitude graph heuristic with a target-node frequency-response multiplier and no phase, interference or time-domain dynamics. Its output categories are thresholded heuristic observations, not calibrated physical measurements. Run #130 remains in progress; its job log retrieval is unreadable and no count is claimed. The recorder/UI integration and any human evidence remain absent.


## Session 54 — Enforce aggregate budget before I/O

list_traces() now performs a metadata-only preflight over eligible direct-child candidates: it validates names, obtains sizes, enforces the per-file limit, and totals candidate bytes. It returns aggregate overflow before calling load_trace() for any candidate. Only a fully preflighted set is read and parsed. The test filesystem records read calls; the aggregate-overflow regression asserts that the read count does not change. Its 1 MiB fixture is now a valid JSON string of exactly 1 MiB, avoiding giant parser diagnostics from raw invalid input.

This closes a gap in the meaning of the 16 MiB budget: previously it limited the amount eventually accepted, but did not prevent the scan from reading/parsing up to the budget before rejection. It still does not prevent a file-size TOCTOU race or guarantee bounded allocation if a file grows after preflight; load_trace() retains its post-read size check, which occurs after allocation.

CI at the time of the change: Runs #130 and #131 were still in progress, with unreadable/truncated logs after the aggregate fixture produced a huge JSON parse diagnostic. No test count or success is claimed for those runs. Commits 98df3da (preflight) and 89bde2c (regression assertion) trigger a fresh workflow; see Session 54 devlog.


### Session 54 CI evidence
Run #133 verifies commit 89bde2c, including the zero-read aggregate-overflow assertion: Godot 4.4.1, 283 passed / 0 failed, job and all steps successful. Run #132 verifies the preflight code commit 98df3da at 282 passed / 0 failed, before the additional assertion. Runs #130/#131 remained in progress with no terminal summary; no result is inferred. Run #134 for the README update was in progress at this note. See Session 54 devlog.


## Verification follow-up — 2026-12-21

Run #134 (prototype README commit 8fb2ffdc2dd26bc818d6b95057f28c1145499c82) subsequently completed successfully. Job test and all workflow steps succeeded; decoded job log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #134](https://github.com/airanpaku-commits/main/actions/runs/50714304868). Run #135, triggered by the CI-recording update in the prototype README (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06), is now the latest run and was still in progress at the time of this follow-up; its Install Godot step was in progress, so no result is claimed. The successful Run #133 remains the code/test evidence for the zero-read assertion.


## Verification follow-up 2 — 2026-12-21

Run #135 (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06) completed successfully after the previous note. Job test and all steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. The log contains one expected JSON parser diagnostic from the small malformed-record fixture; the test job still completed successfully and the summary is explicit. [Run #135](https://github.com/airanpaku-commits/main/actions/runs/50714403442). The latest repository-wide run is now #136 for commit 4f7ace82cb615b8747a045590a234c65874e9c56, currently queued; no result is claimed for #136. The directly relevant code/test evidence remains Run #133 (283/0, including zero-read assertion).


## Verification follow-up 3 — 2026-12-21

Run #136 (commit 4f7ace82cb615b8747a045590a234c65874e9c56) completed successfully. Job test and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #136](https://github.com/airanpaku-commits/main/actions/runs/50714454815). Run #137 for commit 9c3f6bb08ab3aea1164e5d263428772d26886ff0 is the latest run and was queued at the time of this note; no result is claimed. Runs #133–#136 each verify the code/test tree with 283 passed / 0 failed; Run #133 is the direct evidence for the new zero-read assertion.


## 2026-12-21 — Forecast recorder schema v2

The recorder writes schema v2. Each forecast must declare a kind: probability uses a numeric probability in [0,1]; categorical uses none/weak/medium/strong plus optional self-reported ordinal confidence from 1 to 5. Ordinal confidence is not a calibrated probability. Schema-v1 sessions remain loadable and migrate to explicit probability records when read; re-export uses v2. UI integration remains separate and must not fabricate confidence or probabilities.


### Session 55 CI evidence

Run #140 initially failed at 271 passed / 10 failed because the loader compared the JSON-parsed schema version without normalizing its numeric representation. Downstream trace persistence/export/discovery failures followed from recorder load failure. The focused correction normalizes schema_version before validating supported versions. [Run #142](https://github.com/airanpaku-commits/main/actions/runs/50721181909) verifies the corrected code: Godot 4.4.1, all workflow steps successful, **289 passed / 0 failed**. This confirms recorder validation and v1 migration tests, not participant-facing prediction, transfer or enjoyment.


## Session 56 — Player forecast recorder integration contract (2026-12-21)

The current panel's three categorical forecasts are validated before a strike but are retained only in scene-local memory. Recorder schema v2 now has an explicit categorical forecast kind, and SessionRecordingSession provides opt-in capture. The selected next step is a scene-level adapter with this event order: session_started; forecast_committed; action_attempted; action_resolved; outcome_revealed referencing the forecast sequence. Exact target coverage is mandatory. Confidence is omitted unless explicitly self-reported; no category-to-probability conversion is permitted. Recording consent, local-save consent, export consent and delete consent remain distinct. See [Session 56 devlog](../../devlog/2026-12-21-session-56.md). This is measurement plumbing, not evidence of causal understanding or a novel player experience.

Run #143 verifies the preceding schema-v2 code/test tree at Godot 4.4.1, 289 passed / 0 failed. The current HEAD is later documentation; this run is not claimed to cover it.


## Session 57 — Revalidation of the recorder integration gate (2026-12-21)

Run #144 completed successfully for code/test commit `0b6675a`; the decoded job log confirms Godot 4.4.1 and **289 passed / 0 failed**. This validates recorder schema-v2 and consent lifecycle infrastructure, not the scene adapter or participant understanding. Current scene inspection confirms forecasts are still only in `vibration_trace`; no visible recording-consent UI exists. Decision remains to implement opt-in in-memory scene capture first, with separate persistence/export/delete consent. No runtime changes were made in Session 57. See [devlog](../../devlog/2026-12-21-session-57.md) and [Run #144](https://github.com/airanpaku-commits/main/actions/runs/50727963988).


## Session 59 — Phase-transition mismatch (2026-12-21)

The recorder integration gate was re-evaluated against the live scene. The recorder phase is fixed at construction, forecasts are forbidden in `unprompted_exploration`, and the session coordinator has no phase transition operation. Meanwhile, the live vibration UI always shows forecast selectors and requires complete predictions before a strike. A direct recorder hookup would therefore fail to represent the protocol's unprompted-first sequence. Preferred design: append an explicit forward-only `phase_changed` event under the phase being exited, then advance active phase only after a successful append. Hide forecast controls during unprompted exploration and expose them only after an explicit phase boundary. See [phase-transition design](phase-transition-design.md) and [Session 59 devlog](../../devlog/2026-12-21-session-59.md).

Run #145 completed successfully and all returned job steps succeeded, but the connector returned an empty job-log body; its exact test count and engine version are unverified. Run #144 remains the last decoded-log evidence: Godot 4.4.1, 289 passed / 0 failed for commit `0b6675a`. Neither run verifies current HEAD `d31bc7a`.

## Session 61 — Phase-aware participant traces

Recorder schema v3 adds explicit forward-only phase transitions. Event-local phase is historical; `phase_changed` is stamped with the phase being exited. Replay validates the transition sequence and final envelope phase before committing loaded state. V1/v2 remain readable and are normalized to v3 on export. Forecast outcomes cannot cross phase boundaries. The consent coordinator gates phase changes. This is measurement integrity work, not proof of spontaneous discovery. The participant UI still needs an unprompted mode and explicit phase boundary.


## Session 62 — Unprompted-first UI

`main.gd` now begins in `unprompted_exploration`, hides forecast controls, allows observation-only strikes and exposes forecasts only after an explicit player action into `forecast_trial`. The strike path does not compare empty/default forecasts during exploration. Scene-local traces include a phase field. The main-scene regression test covers initial visibility, exploration strike, empty forecast payload, explicit boundary, forecast gating and forecast-trial trace.

The UI phase is not yet connected to `SessionRecordingSession`; there is no participant recording/persistence claim. Holdout Transfer is not implemented. The world remains a fixed small vibration fixture with limited player interventions. See [Session 62 devlog](../../devlog/2026-12-21-session-62.md). CI status must be taken from the decoded logs for Runs #158–#160; no success is inferred from queued/in-progress state.


### Session 62 implementation and CI

The phase UI is now unprompted-first. Run #159 exposed a test-only API misuse (`HBoxContainer.is_hidden()`); the log showed a Godot SCRIPT ERROR and the job failed despite 298/0 assertions. The test now checks `visible`. [Run #160](https://github.com/airanpaku-commits/main/actions/runs/50780743938) verifies `40e6ed2` with Godot 4.4.1 and **312 passed / 0 failed**; all job steps succeeded. This does not validate the later documentation commits, recorder integration, Holdout UI, or any human-experience claim.


## Session 63 — Model semantics and goal-authoring gate (2026-12-21)

### Question
Does the current vibration substrate support adding a player-authored goal now, or would that merely add a goal selector over a largely fixed demonstration?

### Verified implementation facts
- `main.gd` offers one fixed source (metal), a frequency SpinBox, one cable/weight connect-disconnect toggle, and reset. The isolated panel has no player-facing connection operation.
- `TopologyGraph` uses exact string equality for port compatibility and `MAX_CONNECTIONS_PER_NODE = 2`; the live scene has four authored nodes.
- `VibrationModel.propagate()` traverses an undirected graph and retains the strongest amplitude found per node. Its per-node response is a deterministic function of natural-frequency detuning and damping. There is no time-domain integration, phase, wave interference, or calibrated material data.
- The live scene supplies mass=1 and stiffness=100 for every node; damping is 0.1 except the weight at 0.3. These are authored fixture parameters, not measured material properties.
- `VibrationExperiment` maps amplitudes to none/low/medium/strong categories using fixed detection and relative thresholds.

### Hypothesis and alternatives
A player-authored target is only meaningful if the player has enough causal affordances to pursue it through more than one world configuration. Adding a goal picker now was considered but deferred: it risks turning the current single-toggle fixture into a target-specific scoring exercise. Expanding the model into a realistic solver was also deferred because it would introduce substantial physical-model complexity before validating the interaction premise. Selected next gate: create the smallest 2D spatial presentation of the existing components and implement a thin, generic cable-end attachment/detachment controller over the existing graph API.

### Decision rationale
The existing [diegetic topology interaction design](diegetic-topology-interaction.md) already specifies the 2D slice, generic contact compatibility, stable edge identity, invalid-attempt atomicity, and cue-only versus explicit-instruction pilot. Session 63 reaffirms that sequence. The goal contract should be added only after the player can construct materially different topologies without node/edge menus. This advances the experience goal more directly than adding AI or another abstract goal schema.

### CI evidence
The repository-wide workflow-runs endpoint returned 162 runs. [Run #162](https://github.com/airanpaku-commits/main/actions/runs/50780926304) is newest (created 2026-12-21T10:31:01Z), for `daa9fc3`. Its `test` job and all steps succeeded. Decoded log: Godot 4.4.1, **312 passed / 0 failed**. Current HEAD `06c0290` is a subsequent README-only commit and is not the tested SHA. The log includes an expected JSON parser diagnostic from malformed-record test data; final test summary and job conclusion are successful.

### Limitations and next step
No runtime changes or local test execution occurred in this session. The model remains a deterministic strongest-path heuristic, not calibrated physical dynamics; no player study has tested spatial affordance legibility, causal understanding, transfer, agency, or enjoyment. Next: implement the minimal 2D room and generic cable-end interaction, test connect/disconnect identity and atomic invalid attempts, then run CI. Do not add a goal picker until the new interaction permits genuinely different topologies.


### Session 63 CI verification

[Run #163](https://github.com/airanpaku-commits/main/actions/runs/50811440807) verifies documentation commit `7abe4056a5894e323cd4c6cf494cf3c6f9a29db5`: job `test` and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **312 passed / 0 failed**. No runtime code changed in Session 63; this confirms the repository test suite still runs, not the proposed spatial interaction or a human experience.


## Session 64 — Physical endpoint identity and controller boundary (2026-12-21)

### Question
Which graph abstraction should a diegetic cable-end controller call so that the rendered object, physical endpoints, internal cable continuity and removable external attachment remain the same entity model?

### Verified facts
- `PortTopologyGraph` stores component-owned ports and internal links separately from player-created external attachments.
- Its `attach_ports` operation validates endpoint existence, compatibility class, each endpoint's capacity, duplicate attachment in either endpoint order, and coupling range. A successful attachment receives a stable `connection_id` and advances revision once. Rejected operations preserve the attachment list, next identity and revision.
- `detach_attachment(connection_id)` removes exactly one external attachment. The topology projection retains internal and external links with distinct identities.
- CI Run #164's decoded test log includes successful checks for two distinct goal structures using no goal-specific operation; physical cable endpoints; internal transfer continuity; per-end capacity; reciprocal propagation; exact-identity detach; and snapshot isolation.
- The live `main.tscn` remains a single Control scene whose `main.gd` builds a text/control UI. No spatial room, contact-area scene, pointer/touch cable manipulation or interaction controller is present.

### Hypothesis and alternatives
A controller built on the simple `TopologyGraph.connect_nodes(cable_node, target_node)` would erase the distinction between the cable's two physical ends. It could not naturally express per-end compatibility/capacity while preserving the cable's internal link. Rejected: using the simple graph as the spatial cable authority. Selected: a thin controller over `PortTopologyGraph.attach_ports` and `detach_attachment`, with graph-owned validation and identity.

### Decision
The controller stores a held component/port identity, delegates release validation to the port graph, and detaches only by the exact returned `connection_id`. It must not inspect object display names, goal labels, or reproduce compatibility rules. Pickup, cancellation and rejected release must not mutate topology. The existing port graph remains the only source of truth; the vibration adapter consumes its projection.

### Sources
- Repository implementation: `prototypes/exp-001-godot/scripts/port_topology_graph.gd`, `port_vibration_adapter.gd`, `main.gd`, `scenes/main.tscn`, and `tests/test_runner.gd`.
- [Godot 4.8 stable archive, released 2026-12-10](https://godotengine.org/download/archive/).
- [Godot release support policy](https://docs.godotengine.org/en/stable/about/release_policy.html): Godot 4.4 is no longer supported; 4.8 is supported. CI remains pinned to 4.4.1 for now; engine upgrade is a separate compatibility task and was not attempted.

### Exact work and results
No runtime files changed and no local tests were run. Updated the diegetic interaction design, technical design, prototype README and root README; added this dated devlog. Latest repository Actions run at inspection was Run #164 for current HEAD `dd52135ce9daa2be38632943cb9034c904744810`. Job `test` and all listed steps succeeded. Decoded log: Godot 4.4.1, **312 passed / 0 failed**. It includes an expected JSON parse diagnostic from malformed-record test data and a Node.js 20 deprecation warning; neither failed the job. [Run #164](https://github.com/airanpaku-commits/main/actions/runs/50811605189).

### Limitations and negative results
The port graph has deterministic domain tests, but is not connected to spatial input or visuals. The two-goal test demonstrates model-level generic operations, not player-authored goals, player execution, causal explanation, transfer or enjoyment. The main scene remains a text/control demo. Godot 4.4.1 is now on an unsupported branch; pinning it is reproducible but creates maintenance risk. No human participant evidence exists.

### Next step
Implement the smallest deterministic cable-end interaction controller over `PortTopologyGraph`, with tests for hold/cancel non-mutation, valid/invalid release atomicity, exact-identity detach and replayable snapshots. Only then attach a minimal 2D scene. Separately plan a Godot 4.8 compatibility run rather than silently changing the engine pin.


## Session 65 — Cable interaction controller (2026-12-21)

Implemented `CableInteractionController` as a thin input adapter over `PortTopologyGraph`. It stores an exact held component/port without changing topology; release delegates to `attach_ports`; cancel is non-mutating; detach delegates the exact graph-issued connection ID to `detach_attachment`. The graph remains the only authority for compatibility, capacity, duplicate prevention, identity and revision.

Added deterministic tests for hold/cancel non-mutation, valid release and single revision increment, incompatible release atomicity, recovery after rejection, a second independent attachment, exact-ID detach, preservation of internal continuity and unrelated attachments, deterministic snapshots, and unknown-ID rejection. This is controller-level engineering progress only: no spatial scene, pointer/touch wiring, player study or evidence of intuitive discovery exists yet.

CI caution: Run #166 verified the controller-file commit `72a96c0` at 312 passed / 0 failed, but ran before test-runner commit `d82e9da`; it does not verify the new controller tests. No result for the test-runner commit was available when Session 65 was recorded. Do not claim the new tests passed until a matching workflow log confirms them. See [Session 65 devlog](../../devlog/2026-12-21-session-65.md) for exact changes, evidence and limitations.


### Session 65 verified CI update

[Run #167](https://github.com/airanpaku-commits/main/actions/runs/50833726648) verifies controller/test commit `d82e9da7a5d05487449d8849844870161fa3c100`: all job steps succeeded; decoded Godot 4.4.1 log confirms **332 passed / 0 failed**, including the new cable interaction controller tests. The later documentation-only commits are not covered by this run. See `devlog/2026-12-21-session-65.md` for exact step results and limitations.


## Session 66 — Controller-to-world integration audit (2026-12-22)

### Question
Does the Session 65 controller currently enable player-authored topology in the playable experiment, and what is the smallest safe next integration step?

### Verified facts
- `scenes/main.tscn` remains a `Control` root with `scripts/main.gd`.
- `main.gd` still initializes the older `TopologyGraph` over four node IDs (metal, cable, weight, isolated), creates authored metal→cable and cable→weight links, and offers one cable/weight toggle.
- `CableInteractionController` is a separate RefCounted adapter over `PortTopologyGraph`; the live main scene does not instantiate it.
- `PortTopologyGraph` stores component ports, component-owned internal links and external attachments separately. It exposes `attach_ports` and exact-ID `detach_attachment`; no atomic move/replace operation was found.
- `PortVibrationAdapter.build(projection, physical_nodes)` can convert a port projection to the vibration model, but requires an explicit physical-node record for every projected port. This is the viable route to keep the spatial topology and vibration response aligned without inventing physical defaults.

### Hypothesis and alternatives
A spatial room can materially advance the experience goal only if the visible cable geometry, endpoint interaction, authoritative topology and observed vibration all describe the same state. A separate decorative 2D scene over the old toggle would create two sources of truth and would not test the intended experience. Replacing the entire UI at once is also unnecessary and risks losing useful forecast/observation instrumentation.

Selected direction: integrate a small 2D room into the existing experiment, migrate only the vibration topology path to `PortTopologyGraph` plus `PortVibrationAdapter`, and retain prediction/trace controls as temporary instrumentation. Do not add more object types or AI.

### Newly identified transactional requirement
The current controller can attach a held port and can detach by exact connection ID, but the scene must also support dragging an already-attached end. A detach-then-attach sequence is not safe: an invalid target would leave the original attachment lost, and the graph would expose an intermediate topology/revision. Before pointer/touch wiring, add a graph-level atomic reattachment operation or a staged transaction with explicit cancel/commit semantics. Specify whether the connection identity is preserved across a move and test revision/identity behavior.

### CI evidence
Run #167 (ID 50833726648) is the latest directly inspected matching code/test run. Job `test` and all listed steps completed successfully: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log reports Godot 4.4.1 and **332 passed / 0 failed**, including the new controller tests. The expected malformed-JSON diagnostic belongs to the negative trace fixture and is followed by PASS assertions; Node.js 20 deprecation warning is non-fatal. [Run #167](https://github.com/airanpaku-commits/main/actions/runs/50833726648).

The connector returned no run for the documentation HEAD `b5b61cf878f07bb301902691418f9f6da639edae` and does not expose a repository-wide workflow-run listing in this session. Do not claim #167 covers current HEAD or is the latest repository-wide run. No CI failure was observed in the retrieved evidence.

### Limitations and next step
No runtime changes or local tests were made in Session 66. The controller is not wired to a spatial scene; no player study exists; compatibility classes, port capacities, coupling and vibration parameters remain authored; the vibration model remains a strongest-path heuristic rather than calibrated mechanical dynamics. Next: specify and test atomic reattachment/move semantics, then implement a minimal 2D room whose port graph feeds the same vibration adapter used for observations.


## Session 67 — Atomic endpoint reattachment

### Question and hypothesis
Can an already-connected cable end be moved without exposing a detach/attach intermediate state or losing the old connection on cancellation/rejection? A graph-owned replacement operation should provide a single mutation boundary.

### Decision
Add PortTopologyGraph.reattach_attachment(connection_id, held_component_id, held_port_id, target_component_id, target_port_id). The selected attachment is excluded from target-capacity and duplicate checks; the held endpoint must be one of its exact endpoints. On success, only the opposite endpoint changes, the original connection ID/coupling remain, the old attachment is returned for traceability, and revision advances once. On rejection, no graph field changes. The controller exposes reattach_on and clears only transient hold state after the attempt.

### Alternatives
- Detach then attach: rejected because it creates an observable intermediate topology and can lose the original connection.
- Allocate a new connection ID: rejected for a continuous physical connection being moved; stable identity better represents continuity.
- Stage a separate transaction object: deferred; the single synchronous graph mutation is sufficient for this model and avoids unnecessary transaction machinery.

### Evidence and limits
The test runner now asserts incompatible reattachment leaves the full snapshot unchanged, then a valid reattachment preserves connection identity, increments revision exactly once, reports the prior endpoint, and preserves cable internal continuity and another attachment. The change has been committed, but the GitHub Actions lookup for code/test commit 78b2a019ace0a303900b88edcc3a3b6b39234046 returned no workflow run and its combined status was empty. No local Godot runtime is available through this connector, so no passing test claim is made. Prior verified baseline: Run #167, Godot 4.4.1, 332 passed / 0 failed, commit d82e9da; it does not include Session 67.

### Remaining risks
The method is generic but currently models one held endpoint and one replacement target; no multi-edge cable transaction, concurrent mutation, pointer capture, drag threshold, spatial hit-testing, or visual rollback exists. A no-op reattachment to the same current target currently counts as a successful revision-changing mutation and should be considered for explicit idempotent semantics before UI integration. Numeric coupling validation and finite-value validation are not expanded in this change.

### Next step
Add direct graph-level tests for reversed attachment orientation, target capacity exhaustion, duplicate target attachment, unknown connection/held endpoint, and no-op semantics. Then build the minimal 2D room and route its visual connection state and vibration adapter from the same PortTopologyGraph snapshot. Do not claim player experience improvement before a human pilot.


### Session 67 verified CI result

Run #173 (https://github.com/airanpaku-commits/main/actions/runs/50857379174) verifies code/test commit 78b2a019ace0a303900b88edcc3a3b6b39234046. Job test and all listed workflow steps succeeded. Decoded log identifies Godot 4.4.1 and reports **342 passed / 0 failed**. The eight reattachment-specific assertions are visible as PASS lines, including rejection atomicity, retry, stable identity, single revision increment, prior endpoint reporting and continuity preservation. This does not verify the later documentation commits, spatial UI or human outcomes.


### Session 67 refinement: no-op and rejection semantics

A reattachment to the exact current remote endpoint is now idempotent: valid result, unchanged snapshot and no revision increment. The test runner additionally covers a held endpoint that is not part of the selected connection and a full destination port; both reject without changing the snapshot. [Run #177](https://github.com/airanpaku-commits/main/actions/runs/50857803349) verifies code/test commit b4211ac771367b1d20ea0240792832daaf261267 with Godot 4.4.1, all workflow steps successful, **348 passed / 0 failed** in the decoded log. Remaining untested edge cases include reversed attachment orientation and duplicate destination pair under a capacity greater than one.


### Session 68 — Orientation and multi-capacity regression coverage

Question: does the endpoint reattachment logic preserve semantics when the selected held endpoint is stored as attachment B, and does duplicate-pair detection remain independent of free capacity on a multi-capacity port?

Hypothesis: canonical duplicate identity must be orientation-independent, while reattachment must replace only the endpoint opposite the held physical endpoint. Capacity is a separate constraint and must not permit the same physical pair twice.

Decision: add focused regression tests before spatial integration. Alternatives were to proceed directly to 2D interaction or refactor the graph preemptively; tests are lower-risk and establish the invariant before the UI makes orientation bugs harder to diagnose.

Changes in test commit 890e2d2: reverse-oriented reattachment fixture, assertion that stored A is replaced while cable remains B, internal-link preservation, and a capacity-2 hub fixture proving (1) reverse-order duplicate rejection with free capacity, (2) a distinct second cable can attach, and (3) duplicate rejection still holds after partial occupancy with snapshot unchanged.

Verification: Run #179 (https://github.com/airanpaku-commits/main/actions/runs/50868923655) was queued when this note was written. No job steps, decoded log, or test count were available then. Earlier Run #178 verified 348 passed / 0 failed on commit 1b83b32 only; it does not cover 890e2d2. No local Godot binary/test execution was available in this session. No failure has yet been observed, but the new tests remain unverified pending Run #179.

Limitations: no playable spatial scene, pointer/touch integration, hit testing, rendering, or human pilot evidence. The vibration model remains a heuristic and physical parameters remain authored fixtures. Next: inspect Run #179 and decode its job log; if successful, document exact count. Then prioritize the minimal spatial slice using one authoritative PortTopologyGraph snapshot for both rendered attachments and PortVibrationAdapter input. Keep Godot 4.4.1 CI pin under review; official Godot archive lists 4.8 stable on 2026-12-10 and release policy recommends the newest stable for new projects, but do not silently change the CI engine.


### Session 68 verified CI result

Run #179 (https://github.com/airanpaku-commits/main/actions/runs/50868923655) verifies test commit 890e2d2fc74248c8da07116d4c32610156f2ad59. Job `test` and all eight listed steps succeeded. Decoded Godot 4.4.1 log: **362 passed / 0 failed**. Explicit PASS assertions cover B-side held-end reattachment, replacement of only stored A, internal-link preservation, duplicate-pair rejection while a capacity-2 target still has free capacity, acceptance of a distinct second cable, and reverse duplicate rejection after partial occupancy with unchanged snapshot. The logged JSON parse error belongs to the malformed trace-discovery fixture and is followed by passing validation assertions; it is not a job failure. This does not verify the later documentation commits or spatial/player experience.


## Session 69 — Spatial integration boundary (2026-12-22)

### Finding
The current UI cannot be integrated by swapping only its edge array. main.gd still initializes the legacy TopologyGraph with four component IDs and calls VibrationExperiment with component-keyed VIBRATION_NODES. PortTopologyGraph.topology_projection() instead emits one vertex per port. The intended room has at least five vertices: metal contact, cable end A, cable end B, receiver contact, and isolated-panel contact. PortVibrationAdapter.build() enforces exact one-to-one coverage between projected port vertices and explicit physical parameter records.

### Decision
Keep the existing Control scene intact while implementing a separate spatial-room scene. That scene owns one PortTopologyGraph and one CableInteractionController. Both cable rendering and vibration adapter input must derive from the same graph projection and revision. Supply explicit per-port mass/stiffness/damping fixture records; do not silently duplicate component-level values across cable ends or weaken adapter validation.

### Alternatives
- Edge-array-only substitution: rejected because node identity and physical record cardinality differ.
- Adapter-side implicit duplication: rejected because it hides a modeling assumption.
- Separate spatial slice with explicit port fixtures and shared graph snapshot: selected for isolation and auditability.
- Immediate full main-scene rewrite: deferred to avoid coupling unrelated UI changes with topology integration.

No runtime code changed and no local Godot tests ran in Session 69. Run #179 remains the latest listed Actions run and verifies code/test commit 890e2d2: all eight job steps succeeded; decoded Godot 4.4.1 log reports 362 passed / 0 failed. It does not verify Session 69 documentation commits or any spatial scene. Next: implement the isolated room, test graph/controller/renderer/adapter revision agreement, then consider making it the default scene.


## Session 70 — CI reconciliation and spatial integration gate (2026-12-22)

Run #180 subsequently completed successfully for `ae0826658a5a64db05b7f2cb86081f6ec2ab4bf2`: job `test`, all eight steps, and decoded Godot 4.4.1 log **362 passed / 0 failed**. This corrects the queued-at-close note in Session 69. It does not cover later HEAD `a1bf179260a4267bd2f03038b0cd43c27059daf6`; commit-scoped lookup for that HEAD returned no run. Repository-wide latest-run ordering could not be established with the available connector action.

The source audit confirms the current playable scene remains disconnected from `PortTopologyGraph` and `CableInteractionController`. `main.gd` uses the legacy `TopologyGraph`, while the port adapter requires exact physical-record coverage for each projected port. No runtime changes or local tests occurred in Session 70. Do not interpret the 362 passing tests as evidence of spatial interaction or player experience. Next: implement an isolated spatial-room scene, use one authoritative port graph for both rendering and vibration projection, explicitly declare port-level physical fixture records, and test that both consumers use the same graph revision. Official Godot archive lists 4.8 stable (2026-12-10); release policy marks 4.8 supported and 4.4 EOL: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.


## Session 71 — Latest Actions and source re-audit (2026-12-22)

The repository-wide Actions endpoint returned 181 runs; newest Run #181 (ID 50891166668) completed successfully for SHA `990bc1e275d45f31d6c60ba1fabfa81ef9a6dd4e`. Job `test` and all eight listed steps succeeded. Decoded logs identify Godot 4.4.1 and end with **362 passed / 0 failed**. A deliberately malformed JSON fixture emits a parser error, followed by PASS assertions validating malformed-record handling. This run does not cover current HEAD `75bc3f6c5fbcac00566f71197cd15bb0d6a89acc`.

Source re-audit confirms `main.gd` remains Control-based and uses legacy component-level `TopologyGraph`; the cable controller uses `PortTopologyGraph`; the vibration adapter rejects incomplete or extra physical records and requires exact coverage of every projected port. Do not duplicate component physical records implicitly or maintain a second render-only graph. No runtime code or local tests changed in Session 71.

Next: implement an isolated room with one authoritative port graph, explicit physical fixture per projected port, and shared projection/revision for rendering and vibration. Add scene-level interaction and graph/adapter revision-consistency tests before changing the default scene. Godot's current official policy recommends newest stable Godot 4 and lists 4.8 supported; the current displayed table omits 4.4, so this session does not label 4.4 EOL. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.


## Session 72 — Adjacent-work boundary and experience target (2026-12-22)

Related work includes Multiverse Mechanica (ICLR 2026), a testbed for model mechanic-learning with authored ground-truth mechanics and causal counterfactual annotations, and Player-Driven Emergence in LLM-Driven Game Narrative (IEEE CoG 2024), which studies emergent narrative through LLM-driven NPC interaction. These are adjacent but do not directly test player manipulation of a physical causal topology. This is not evidence that the proposed experience is unprecedented; a broader systematic review across sandbox, construction, immersive-sim, programming and systemic games remains necessary. The current research hypothesis is that players can alter a causal substrate through legible actions, observe consequences, and transfer a discovered affordance to a structurally different context. Prioritize the spatial slice over adding an LLM or more authored goals. See [adjacent-work boundary](adjacent-work-boundary.md) and [Session 72](../../devlog/2026-12-22-session-72.md).


## Session 73 — Spatial topology integration

The first isolated spatial slice now instantiates one PortTopologyGraph and CableInteractionController. Its graph declares five ports: metal/contact, cable/end_a, cable/end_b, receiver/contact and panel/contact. The cable's internal transfer link remains separate from its two external attachments. Explicit per-port mass/stiffness/damping fixture records cover all five projected vertices.

`SpatialRoom._refresh_shared_state()` obtains one `topology_projection()`, stores it for drawing, and passes that same projection to `PortVibrationAdapter.build()`. It records rendered and adapted revisions so scene tests can assert agreement. Endpoint drag uses `begin_hold` plus graph-owned `reattach_on`; rejected moves preserve the old attachment, and Escape cancels without graph mutation. Space invokes the existing deterministic vibration experiment.

The new scene is deliberately not the default scene. The current model remains a strongest-path heuristic; spatial coordinates and physical parameters are authored fixtures. Mouse-only input and qualitative feedback have not been usability-tested. Scene-level regression assertions were added, but Run #185 was queued at documentation time; no result is claimed. See [Session 73 devlog](../../devlog/2026-12-22-session-73.md).

Next gate: verify Run #185's decoded logs; then test touch/drag discoverability, add a materially different topology/transfer task, and only later consider replacing the default scene.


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


## Session 74 — Application entry and return path

The spatial port-topology experiment is now reachable from the normal main UI through an explicit button; the main scene remains the default launch scene. The spatial scene returns to the main UI on Backspace, while Escape continues to cancel an active cable hold. This keeps the legacy experiment and the new spatial experiment separately accessible.

The button existence/label is covered by a new scene-level regression assertion. The actual scene-switch and return path are not yet exercised by an automated end-to-end test. Run #190 (372/0 on Godot 4.4.1) predates these changes. Commit-scoped lookup for the Session 74 test commit returned no matching push run; current changes remain unverified by CI. Do not infer a pass from Run #190.

Next verification gate: confirm the new code/test SHA in Actions, inspect all job steps and decoded logs, and add an end-to-end scene-navigation assertion before treating the integration as complete. Touch input and human discoverability remain untested.


### Final Session 74 CI verification

Repository-wide Actions enumeration via the GitHub REST endpoint now shows Run #196 as newest at the final check; it verifies documentation HEAD `80bca32c00fd1fe7f50e4413a401461cba59e441`. Run #196 (ID 50944583405), job `test` ID `157268779229`, completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded log identifies Godot 4.4.1 and reports **373 passed / 0 failed**. URL: https://github.com/airanpaku-commits/main/actions/runs/50944583405.

The test commit itself is `635392ee6b6823b9ab15df51098d0a0e6084cf9b`; Run #194 (ID 50944492321), job `157268474935`, independently verifies that exact code/test SHA with all eight steps successful and **373 passed / 0 failed**. Run #195 (ID 50944510490) verifies the intervening spatial-return script commit `2997043a86a19874ce539d74f4fdccf05b4dc5dd`, all eight steps successful, **372 passed / 0 failed**. These logs use Godot 4.4.1.

No Session 74 code/test failure was found. The deliberately malformed JSON trace fixture emits an expected parser diagnostic; its validation assertions pass, and the workflow's script-error guard does not fail. The Node.js 20 deprecation warning remains in cleanup for actions/checkout@v4; it does not fail the run.


### Touch interaction boundary (Session 75)

Touch index 0 maps to the existing cable endpoint hold/release controller with larger hit radii. No separate topology path is introduced. Synthetic InputEventScreenTouch coverage does not validate device coordinates, gesture cancellation, preview feedback or multi-touch. See [Session 75 devlog](../../devlog/2026-12-22-session-75.md).


## Session 76 — Touch feedback audit

Run #199 verifies Session 75 test commit `efa81e0d3ff9bf9cf9ae1f52ca4c065c2ede203f`: all eight job steps succeeded and decoded Godot 4.4.1 logs report **374 passed / 0 failed**. The synthetic touch-release test passes. A malformed-JSON diagnostic is expected from the trace-discovery negative fixture; its assertions pass and the job succeeds. Current documentation HEAD `7561f4d` is not covered by that run.

Source audit of `spatial_room.gd` confirms touch-down begins a graph-controller hold and touch-up resolves a target and reattaches through the same graph authority as mouse input. There is no live drag preview or prospective-target highlight. This is an interaction-feedback gap, not evidence that release-based touch movement fails. No runtime changes, local tests or device tests occurred in Session 76. Next: introduce a presentation-only candidate state updated by pointer/touch motion; mutate topology only on release, and test preview clearing, cancellation and unchanged revision before release. No human evidence of discoverability or transfer exists. See [Session 76 devlog](../../devlog/2026-12-22-session-76.md).



## Session 77 — Current verification boundary (2026-12-22)

Current main HEAD is `3c57b031cb2be11b777716a74f65e17142a61d65`; commit-scoped push lookup returns no run for this documentation commit. Run #199 (ID `50953826676`) remains the latest directly verified relevant run: it checks out test SHA `efa81e0d3ff9bf9cf9ae1f52ca4c065c2ede203f`, all eight job steps succeed, and decoded Godot 4.4.1 logs report **374 passed / 0 failed**. The touch-release assertion is PASS. The malformed JSON diagnostic belongs to the intentional negative trace fixture; its validation assertions pass. Do not attribute this count to later documentation HEAD. The connected GitHub tool did not expose repository-wide Actions enumeration, so #199 is not asserted to be newest overall.

All-state issue/PR searches returned zero open issues, zero closed issues, and zero PRs; therefore no new issue/PR comments or reviews were available to inspect since 2026-12-21T23:28:00Z. Discussions capability/access remains unverified. No replies or reactions were made.

No code or tests changed in Session 77. Next: implement presentation-only drag candidate feedback, keep topology mutation on release, and add deterministic preview/cancel/revision tests before a human transfer pilot.


## Session 78 — Presentation-only drag candidate preview

The spatial interaction now maintains transient drag presentation state separately from topology. Pointer/touch motion resolves a nearby candidate port and draws a tether from the held endpoint plus a candidate ring. The currently held endpoint is not a candidate. Moving outside all candidate radii clears the highlight. Release remains the only point that calls graph-backed attach/reattach; Escape/cancel and release clear preview state. The preview deliberately does not predict compatibility or capacity, which remain graph-authoritative.

The regression assertions verify candidate selection, invalid-target clearing, and unchanged graph revision during preview. Commits: `178ad04`, `1f9adfe`, `5bc89f5`. Run #202 for test SHA `1f9adfe40d0c6870fdfda4fdb8b1d1e3e9ba6785` was still in progress at the time of recording and predates the rendering-order correction `5bc89f5`; no passing test count is claimed. The final current HEAD remains CI-unverified until a matching run is inspected. No local Godot test, device test, or human study occurred.

Design trade-off: the candidate ring communicates proximity, not validity. Showing compatible/incompatible states could reduce frustration but may reveal the causal rule and reduce discovery. Keep the preview neutral until a human pilot tests both legibility and inference.

Next: verify CI for the final preview implementation; then evaluate pointer-cancel behavior and a structurally different transfer arrangement. No novelty, agency, causal-understanding, or enjoyment claim is justified yet.


### Session 78 CI result and boundary

[Run #202](https://github.com/airanpaku-commits/main/actions/runs/50980947732) verifies test commit `1f9adfe40d0c6870fdfda4fdb8b1d1e3e9ba6785`: job `test` ID `157388642999`, all eight steps successful, decoded Godot 4.4.1 log **376 passed / 0 failed**. The two preview assertions explicitly pass: candidate highlight without graph mutation, and clearing when outside all candidate radii without graph mutation. This run predates draw-order correction `5bc89f5` and Escape-cancellation test commit `fb4cbef`; neither later change is covered. The malformed-JSON trace fixture diagnostic is expected and followed by passing validation assertions. Current final HEAD is not CI-verified. The connector exposes commit-scoped runs only, so repository-wide newest-run ordering is unavailable.


## Final preview regression verification — Run #204

Run #204 (ID `50981075057`) verifies test commit `fb4cbef233c42a0b78f3b49a33fa7fe009534ae7`, whose parent includes the rendering-order correction `5bc89f5`. Job `test` ID `157389064538` completed success. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout and Complete job. Decoded log identifies Godot 4.4.1 and **378 passed / 0 failed**. Explicit PASS lines cover candidate highlight without topology mutation, candidate clearing outside all target radii without topology mutation, and Escape clearing both preview and held state without topology mutation. URL: https://github.com/airanpaku-commits/main/actions/runs/50981075057.

Run #202 remains useful evidence for the initial preview tests at 376/0, but #204 supersedes it for the complete preview/cancel behavior. The intentional malformed-JSON trace fixture diagnostic and checkout Node.js 20 deprecation warning are non-fatal; the workflow completed successfully. No failure remains in the preview test path.

Boundary: #204 verifies the runtime/test SHA `fb4cbef`. Documentation commits after it are not covered by this run. The GitHub connector has no repository-wide Actions-list action in this session; the newest repository-wide run cannot be independently enumerated. Current documentation HEAD is therefore not claimed CI-verified, though no runtime code changed after the tested SHA.


## Adjacent-work check — rule-changing play

A fresh literature search found the CHI 2026 paper “Player Discretion is Advised: Designing for Rule-Changing Play” (Doruk Balcı, Jo Iacovides, Ben Kirman). Its abstract describes a multiplayer game study centered on players inventing personal play-practices through changing rules and parameters, and identifies opening up digital rules/parameters, surfacing internal rules, and leaving room for internal goals as design themes. This is materially adjacent to the project's player-authored causal-topology hypothesis. It does not establish that the current cable-topology interaction is already covered, but it rules out broad claims that player-authored rule-changing play itself is unprecedented. A systematic comparison should now distinguish (a) authored rule/parameter editing, (b) player-created causal connectivity, (c) emergent mechanics, and (d) transfer of discovered causal relations to a held-out structure. Source: https://hcirxiv.org/2026.chi.1426/ (CHI 2026; DOI 10.1145/3772318.3791736).

## Session 79 — Experience hypothesis and transfer pilot design (2026-12-22)

A current adjacent-work scan found the CHI 2026 paper *Player Discretion is Advised: Designing for Rule-Changing Play* (Balcı, Iacovides & Kirman; published 2026-04-17). It studies player-created play-practices through rule/parameter changes. Player authorship and rule-changing are established design territory, not novelty claims. The narrower hypothesis is spatial causal-network rewiring plus immediate observation and unaided transfer to a held-out topology. This remains unproven.

The proposed pilot uses topology A for neutral exploration and topology B as a structurally different held-out transfer task. Capture a prediction before the first intervention, action sequence, valid transfer, intervention count/time, causal explanation, perceived authorship and frustration. A 5–8 person pilot is formative qualitative work only. No participants or data were collected in Session 79.

Run #204 verifies test SHA fb4cbef233c42a0b78f3b49a33fa7fe009534ae7: all eight job steps succeeded; decoded Godot 4.4.1 log reports 378 passed / 0 failed. Run: https://github.com/airanpaku-commits/main/actions/runs/50981075057. Current documentation HEAD is later and is not claimed CI-verified. No runtime changes or new tests in this session.

See [adjacent-work boundary](experiments/exp-001/adjacent-work-boundary.md) and [technical design](experiments/exp-001/technical-design.md). Next: inspect the full CHI paper and related causal-mechanic-learning and sandbox/construction literature; then implement a held-out topology with prediction capture.


## Session 80 — Causal mechanic learning boundary (2026-12-22)

The ICLR paper *Multiverse Mechanica* establishes a substantial adjacent line: formal game mechanics as causal graphs/counterfactual constraints, with a playable testbed that emits parallel-world contrasts for evaluating generative-model mechanic learning. Thus causal graphs, counterfactual mechanics, and playable causal-mechanic testbeds are not novel by themselves. The paper's stated target is model learning, not human discovery/transfer through spatial manipulation. This is a scope distinction, not evidence of no human precedent.

Revised experience hypothesis: a person spatially intervenes on a causal network, observes consequences, and independently adapts the relation to a non-isomorphic held-out topology. Required measures: prediction before intervention, action sequence, first valid transfer, intervention count/time, and explanation specificity. Only collect traces with explicit consent; no collection has occurred.

Source: https://openreview.net/pdf/d9b7c8ebcf5977d2594f046f8290013a319c9ef5.pdf (ICLR paper, sections 1–4). Code: https://github.com/ricardocannizzaro/multiverse-mechanica. Institutional metadata gives ICLR 2026 whereas the manuscript labels ICLR 2025; reconcile before formal publication.

No runtime code changed in Session 80. Latest repository-wide run at inspection was #205 (ID 50990263698), verifying SHA 1cca2cd, all eight job steps successful, decoded Godot 4.4.1 log 378 passed / 0 failed. Current HEAD 8e6c73c is a later docs-only commit and is not covered. https://github.com/airanpaku-commits/main/actions/runs/50990263698

Next: build a held-out, non-isomorphic topology with deterministic task-equivalence tests and pre-intervention prediction capture. Do not recruit participants until consent and storage flows are tested end-to-end.


## Session 81 — Held-out transfer task contract (2026-12-22)

The next experiment is not another generic graph-operation test. It is a transfer probe across two different structures. Topology A teaches no explicit rule: the participant explores a source–cable–receiver chain. Topology B changes component identities and graph structure by introducing a three-contact junction, a decoy branch, a second cable and a suspended target. The candidate learned relation is reciprocal path continuity. The full trial sequence, measures, falsification criteria, negative control and engineering gates are in [`held-out-transfer-task.md`](held-out-transfer-task.md).

Decision: keep the evaluator's source/target IDs separate from participant-facing interaction and trace data. Do not let the resolver or UI receive the expected answer. Separate task completion from prediction accuracy and causal explanation. No participant data is collected before explicit consent; trace persistence/export remain separately consent-gated.

This is a specification, not implementation. The B topology has not yet been built, its difficulty is unknown, and the existing vibration approximation remains a strongest-path heuristic. No novelty or transfer claim is supported.


## 2026-12-22 — Held-out topology B model slice

The held-out transfer task has advanced from specification to a model-only fixture. `HeldOutTransferFixture.build()` constructs B from data passed to `PortTopologyGraph.register_component` and `attach_ports`: source block, three-port junction, decoy resonator, second cable and suspended plate. The junction has one internal link from source contact to transfer contact; its decoy contact has no internal link. The cable's internal transfer remains component-owned. The target endpoint is initially free.

The fixture returns a graph projection and separate physical-node parameters for the existing adapter. The test runner uses the same generic adapter and vibration experiment as A. It checks target/decoy silence before intervention, target response after attaching the free cable endpoint, decoy silence after the intervention, and reverse target-to-source propagation. B has eight port vertices and five initial edges; the intervention adds one edge. A is a four-vertex, three-edge chain, so the fixtures differ in graph size as well as junction degree.

This does not yet implement the participant-blind evaluator. Evaluator IDs are currently fixture metadata used by tests; the next step must keep them outside any participant-facing scene/controller API and ensure traces do not expose the expected target. The room is not rendered, the trial sequence is not wired, and no human evidence exists. Physical parameters and the junction's isolated decoy contact are authored assumptions. Actions lookup for the implementation SHA returned no run; CI status and the new test count remain unverified.


### Session 82 — held-out topology B model verification

The model-only B fixture reuses the generic port graph and vibration adapter. Run #209 verifies implementation/test commit `56db791257d8e6958bae9ea83df127fee3129514`: Godot 4.4.1, all eight workflow steps successful, **390 passed / 0 failed**. The added tests establish that the target and isolated decoy are silent before intervention, generic attachment enables target response, the decoy remains silent, and the path propagates in reverse. This does not validate the scene, evaluator boundary, physical realism or human transfer. See [Session 82](../../devlog/2026-12-22-session-82.md).

## Session 83 — Rendered held-out room and meaningful alternative

The held-out topology is now available as a separate player-facing room. It reuses `HeldOutTransferFixture`, `PortTopologyGraph`, `CableInteractionController`, and `PortVibrationAdapter`; the room's rendered projection and adapter revision are refreshed together after successful attachment/reattachment. The main menu exposes a separate entry and does not replace topology A.

A design audit found that the original B fixture offered only one free compatible destination, so a player could succeed by choosing the only available port rather than transferring a causal relation. The junction's decoy contact was changed to capacity two. The free cable endpoint can now attach to the already-occupied decoy contact or to the suspended target. The decoy route should produce a decoy response while the target remains silent; reattaching the same cable endpoint to the target should make the target respond and the decoy fall silent. This is a stronger choice/feedback probe, but the expanded test is not yet verified.

Failure history: Runs #215/#216 exposed over-escaped port-position keys (parse error at line 10); commit `5e15e31` corrected them. Run #218 verified that first playable version at **401/0** on Godot 4.4.1. Run #221 then failed before test execution because the added alternate-route test redeclared local `attached`; commit `6f2c7b0` renamed the target attachment variable. No passing CI result is claimed for that correction yet.

Current boundary: no participant-blind evaluator is wired into the room, no prediction is captured before B's first intervention, no touch support/device test exists, and no human transfer evidence exists. Fixture physical parameters are illustrative; the strongest-path vibration heuristic is not calibrated wave physics. Do not infer learning or novelty from the model tests.


### Session 83 CI verification

[Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483) verifies the alternate-route implementation/test SHA `6f2c7b0e2b150fb992df5143265644717f9cfe3b`. Godot 4.4.1; job `test` and all eight listed steps succeeded; decoded log: **404 passed / 0 failed**. The new scene assertions pass for the decoy-only alternate route and the subsequent target route using the same cable endpoint. This is model/scene test evidence only. The later documentation commits are not covered by this run.


## Session 84 — B trial integration gap (2026-12-22)

The B room currently owns graph construction, drag/reattach, rendering, vibration adaptation and strike display only. It does not call the existing `PredictionTrial`, `SessionRecordingSession`, `SessionEventRecorder` or `SessionTraceStore` APIs. Therefore the repository's tested forecast/consent/storage components do not yet establish a valid participant measurement in B.

The next slice is a consent-first lifecycle: explicit recording consent; unprompted B exploration; forecast committed before the first intervention; intervention and outcome events; completion; optional local persistence under separate consent; optional export under its own consent. Evaluator-only target knowledge must remain outside room/controller/trace data. The existing `MatchedTrialRunner.run_blind` is not a sandbox because a Callable may capture external state. Add tests that inspect actual participant-facing payloads and exported JSON, not only method signatures.

Run #222 verifies the current room/test SHA `6f2c7b0e2b150fb992df5143265644717f9cfe3b` on Godot 4.4.1 with 404/0 and all eight steps successful. This audit changes documentation only; it adds no runtime or test evidence. See [Session 84](../../devlog/2026-12-22-session-84.md).


## Session 85 — Revalidating the B trial boundary (2026-12-22)

### Question and hypothesis
Can the current B room be used as a valid held-out transfer trial, or does it only demonstrate a deterministic graph intervention? Hypothesis: the room is a playable interaction substrate, but without a pre-intervention B forecast, an explicit recording-consent lifecycle and participant/evaluator separation, its interaction cannot be interpreted as evidence of unaided transfer.

### Verified repository and Actions state
- Default branch: `main`. Current HEAD at inspection: `75703a0f822fe1bdd9cb0bc0de1aa9e9d968721b` (documentation-only, “Record current Godot support status in Session 84”).
- Commit-scoped push lookup for that HEAD returned no workflow runs.
- The latest directly retrievable relevant run is [Run #222](https://github.com/airanpaku-commits/main/actions/runs/51034273483), for test SHA `6f2c7b0e2b150fb992df5143265644717f9cfe3b`. Job `test` (`157565947522`) completed successfully. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log identifies Godot 4.4.1 and explicitly ends `TEST SUMMARY: 404 passed, 0 failed`.
- The log contains an expected JSON parse diagnostic from the deliberately malformed trace-discovery fixture; subsequent assertions for mixed directory contents, deterministic ordering and invalid-record reporting pass. Checkout also emits a non-fatal Node.js 20 deprecation warning for actions/checkout@v4.
- Run #222 verifies the code/test SHA above, not current documentation HEAD. The connected Actions surface provides commit-scoped run lookup but no repository-wide run-list action in this session; #222 is therefore the latest directly verified relevant run found, not a proven repository-wide newest run.

### Source audit and findings
- `prototypes/exp-001-godot/scripts/held_out_room.gd` constructs the fixture, graph controller and vibration adapter; it supports mouse hold/drag/release, neutral proximity preview, Space strike and Backspace return. Its `strike()` method returns model observations for display, but does not record them.
- The room does not instantiate `PredictionTrial`, `SessionRecordingSession`, `SessionEventRecorder` or `SessionTraceStore`. No B forecast is committed before the first intervention, and there is no recording-consent UI or B event trace.
- The fixture's returned dictionary includes source, target and decoy identifiers. The room currently consumes only graph and physical-node data, but this is not a robust evaluator boundary: fixture and participant-facing scene share a code path. `MatchedTrialRunner.run_blind` remains a callable-based API boundary, not a sandbox against captured external state.
- Existing isolated tests establish recorder phase rules, explicit recording consent, separate persistence/export consent, and participant-safe export. They do not establish end-to-end integration in B.

### Alternatives and decision
- Add more topology mechanics: rejected; the next validity risk is trial instrumentation and information leakage, not graph expressiveness.
- Persist every interaction automatically: rejected; conflicts with explicit recording and separate persistence consent.
- Add only a prediction widget: rejected; without phase ordering and a trace contract it could accept predictions after the first intervention or leak evaluator labels.
- Decision: implement the next slice as a dedicated B trial coordinator/state machine, leaving `HeldOutRoom` responsible only for public interaction and observation. Start a B-specific consented recording in `forecast_trial`; require a complete forecast for the visible response targets before allowing any graph mutation; then transition to `holdout_transfer`. Record attempts and outcomes using participant-visible identifiers only. Keep evaluator target scoring in a separate test/evaluation object that is not passed to the room, controller or recorder. Finish the session before offering optional persistence and optional export, each behind its own consent.

### Exact work and results
- Re-read the B room, transfer fixture, prediction validator, recording-session wrapper, event recorder, trace store, test runner and held-out task specification.
- No source code or tests changed in this session. No local Godot execution was performed.
- Actions evidence remains Run #222: **404 passed / 0 failed**, Godot 4.4.1, all eight steps successful, on `6f2c7b0`. This does not verify current HEAD or the proposed coordinator.

### Comment watch
- Since checkpoint `2026-12-21T23:28:00Z`, open issue search returned 0, closed issue search returned 0, and all-state PR search returned 0. No new issue/PR comments, reviews or inline review comments were available; no external stable IDs were observed.
- Repository metadata returned by the connector does not expose the Discussions capability flag, and no Discussions listing action was available. Discussions could not be independently checked; do not infer disabled status.
- No replies or reactions were made.

### Limitations and unresolved questions
- No participant has used B; no unaided transfer, causal explanation, agency, novelty or enjoyment evidence exists.
- B remains mouse-oriented; the current synthetic touch tests in A do not establish B touch usability.
- No pre-intervention B prediction, integrated action/outcome trace, or participant/evaluator boundary exists.
- Physical parameters remain authored fixtures; the strongest-path model is not calibrated wave physics.
- The B task's difficulty and visual ambiguity remain untested. The visible decoy route may still encourage answer-seeking rather than causal exploration.

### Next step
Build and test the coordinator/state machine with synthetic sessions first: declined consent must create no recorder; forecast must precede all interventions; first intervention must lock forecasts; action attempt/resolution and observation events must be ordered; finish must close capture; persistence and export must each be independently denied by default. Inspect the actual exported JSON for evaluator identifiers before any usability dry run or recruitment.

No paid AI APIs, external costs, public posts/issues/discussions, replies or reactions were used.


## Session 86 — Forecast outcome chronology (2026-12-22)

The recorder previously required `outcome_revealed` to occur in the same phase as its `forecast_committed` event. That contradicted the held-out B protocol: commit the forecast in `forecast_trial`, transition to `holdout_transfer`, intervene, then reveal the outcome. The restriction has been removed. A reveal must still reference an earlier forecast, match its complete target set, and may occur only once. The event retains the phase active at reveal time; sequence and phase replay remain append-only. The regression now verifies a forecast in `forecast_trial` followed by a reveal in `holdout_transfer`, including schema-v3 round-trip.

This is a recorder contract correction only. It does not integrate B's UI, consent lifecycle, participant-safe identifiers, persistence or export. See [Session 86](../../devlog/2026-12-22-session-86.md). CI for the final correction was pending when recorded; do not claim a test count until the decoded matching run is inspected.


### Session 86 verified CI

[Run #229](https://github.com/airanpaku-commits/main/actions/runs/51069022298) verifies final recorder/test commit `922d52f4cf070dcf614e0c476a4dca3cc30ac450`: all eight job steps succeeded, decoded Godot 4.4.1 log **405 passed / 0 failed**. [Run #230](https://github.com/airanpaku-commits/main/actions/runs/51069158907) verifies the subsequent documentation commit `9a97910f81ea5dccacc682d6477bfd94498bfc20`, also **405/0** with all eight steps successful. The two intermediate runs are preserved as failures: #227 (403/1) because the forecast-phase index was removed before its guard, and #228 (402/3) because the incomplete replacement still rejected outcomes across phases. The final fix removes both the obsolete index and guard. The regression now passes. These results validate the recorder contract only, not B UI integration or participant outcomes.


## Session 88 — B room participant/evaluator boundary audit (2026-12-23)

A source audit found that `HeldOutRoom` still constructs `HeldOutTransferFixture` directly, stores its graph/physical data, uses semantic component/port IDs in the room interaction path, and hardcodes the strike source as `source_block/contact`. The fixture result also carries evaluator-oriented source/target/decoy identifiers. This means the Session 87 three-part architecture remains a design contract, not an implemented boundary. Adding a coordinator around this room now would not make the participant/evaluator separation robust.

Decision: split fixture output before coordinator integration. The room should receive only neutral participant object/port identifiers, graph data, physical parameters, and a neutral strike-source identifier. The evaluator key must be retained separately and supplied only to post-trial scoring. Test the actual room API, participant events and exported JSON with a sentinel evaluator-only value. This remains an application boundary, not a same-process security sandbox.

Actions recheck: [Run #231](https://github.com/airanpaku-commits/main/actions/runs/51069361623), job `test` ID `157685673420`; all eight steps succeeded; decoded Godot 4.4.1 log reports **405 passed / 0 failed**. It tests SHA `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`, not current HEAD. Current HEAD's commit-scoped push lookup returned no run; no global latest-run enumeration was available in this connector session. No runtime changes or new tests were made in Session 88.

See [Session 88 devlog](../../devlog/2026-12-23-session-88.md). No human transfer or novelty evidence exists; recruitment remains closed.


## Session 89 — B participant/evaluator construction boundary (2026-12-23)

Source inspection confirms a concrete gap between the Session 87 design contract and implementation: HeldOutRoom._ready() consumes HeldOutTransferFixture.build() as a single dictionary; that dictionary includes graph/physical data and semantic source_vertex, target_component, target_port, and decoy_vertex metadata. HeldOutRoom.strike() hardcodes source_block/contact, and its rendering/input helpers use semantic component IDs. Existing fixture tests and the generic evaluator_secret export test do not prove separation through the actual B room path.

Decision: before adding coordinator orchestration, change fixture construction to expose separate participant-room and evaluator-key outputs. The participant output should contain only graph, physical values, neutral stable IDs, public strike-source ID, and display labels; evaluator role mappings/expected relation stay in a separate value never passed to room/controller/recorder/coordinator. Neutral identifiers are only an application-level hygiene measure, not a same-process security sandbox.

Required regression: inject a unique evaluator-only sentinel through evaluator fixture metadata, instantiate the participant room from only the public definition, record a representative forecast/action/observation trace, export it through the actual trace store, parse the exported JSON, and assert that the sentinel and evaluator key are absent. Also assert that room/controller/coordinator constructors receive no evaluator object and no raw fixture dictionary. Keep existing graph topology and observation behavior unchanged.

Evidence: Run #231 job 157685673420 was rechecked; all eight steps succeeded and decoded Godot 4.4.1 log reports 405/0 for SHA 6f8e8ee2c4fcca640c635c9ebb3258326d4b25df. It does not cover current HEAD. Session 89 changed documentation only; no code, local test, or new CI result is claimed. See devlog/2026-12-23-session-89.md.


## Session 90 — Revalidated B boundary and Actions evidence (2026-12-23)

The Session 89 construction gap remains in runtime code: HeldOutTransferFixture.build() returns a combined dictionary with graph/physical data and evaluator-role identifiers; HeldOutRoom consumes it and hardcodes the semantic strike source. B has no forecast/consent/recording coordinator integration. Do not layer the coordinator on top of this API.

Decision: split participant-only room definition from a separate evaluator key, replace participant-facing component/port IDs with neutral stable IDs, and test the actual room/event/export path using a unique evaluator sentinel before coordinator work. This is an application boundary, not a security sandbox.

[Run #231](https://github.com/airanpaku-commits/main/actions/runs/51069361623), job 157685673420, was rechecked: all eight steps succeeded; decoded Godot 4.4.1 log reports **405 passed / 0 failed** for SHA `6f8e8ee2c4fcca640c635c9ebb3258326d4b25df`. Current HEAD `f9bd5d7c5dd4f24e06d6c9cba3750b21e9189f2d` has no commit-scoped run. No repository-wide latest-run enumeration is available through the connected Actions surface. Session 90 made no runtime changes, ran no local tests and triggered no CI. See [Session 90 devlog](../../devlog/2026-12-23-session-90.md).


## Session 91 — Public repository and evaluator ground-truth boundary (2026-12-23)

The repository is public, so a committed evaluator key is not secret. Moving source/target/decoy mappings into a separate file, resource, class, or dictionary does not create a blind evaluation boundary: participants can inspect the repository or distributed client. Neutral IDs are useful only to reduce accidental semantic cues in the participant UI and traces.

Decision: participant runtime must not receive evaluator role mappings or expected path. The public repository may contain public regression fixtures and expected results, but these must be labelled non-blind. For a genuinely blind human trial, ground truth must be held in a separately controlled offline evaluator that is not included in the public repository or participant package. The evaluator receives a completed participant trace after the session and scores it against separately controlled ground truth. This avoids a paid service or hosted server at the current prototype stage, but requires documented custody/versioning of evaluator data. If this separation cannot be maintained, report the task as a public transfer exercise rather than a blind benchmark.

This decision supersedes any implication that a separate GDScript object alone can hide evaluator information. It does not replace the need to split the current combined fixture output, neutralize participant-facing IDs, and test the actual room/event/export path with a test-only sentinel.

Adjacent work checked in Session 91:
- *Player Discretion is Advised: Designing for Rule-Changing Play* (CHI 2026), DOI 10.1145/3772318.3791736: player-authored rule changing is already an active design topic; it is not itself our novelty claim.
- *People use fast and flat simulation to reason about new games* (Nature, 2026-07-15): evidence about novice reasoning in unfamiliar games, not evidence about this prototype.
- *From Gameplay Traces to Game Mechanics: Causal Induction with Large Language Models* (ICLR 2026): useful distinction between trace, inferred mechanism and ground-truth scoring; not evidence of human learning or enjoyment.

[Session 91 devlog](../../devlog/2026-12-23-session-91.md) records source facts, alternatives, limitations and test status. Session 91 changed documentation only; no local tests or CI were run.


## Session 92 — B participant boundary remains unimplemented (2026-12-23)

Revalidated the actual source after Session 91. `HeldOutTransferFixture.build()` still returns a combined graph/physics/evaluator-role Dictionary; `HeldOutRoom._ready()` consumes it directly and `strike()` hardcodes the semantic source. Existing tests verify topology and recording components separately, not an end-to-end participant-only room → event → trace export boundary. Do not add coordinator orchestration until this boundary is split and a unique evaluator-only sentinel is proven absent from the actual room and exported JSON.

Decision: keep true evaluator ground truth outside this public repository and participant package. Public expected answers may remain only as explicitly labelled non-blind regression fixtures. This session made no runtime/test changes and ran no local tests. Latest repository-wide Actions result inspected is [Run #231](https://github.com/airanpaku-commits/main/actions/runs/51069361623): all eight steps succeeded, decoded Godot 4.4.1 log **405 passed / 0 failed** for SHA `6f8e8ee...`; current HEAD is not covered. See [Session 92 devlog](../../devlog/2026-12-23-session-92.md).


## Session 93 — Precise participant construction and trace-content boundary (2026-12-23)

Source audit refinement: `HeldOutRoom._ready()` receives the combined fixture Dictionary only as a local variable and retains only `graph` and `physical_nodes`; it does not retain target/decoy/source metadata fields. Therefore the room-object retention claim in earlier summaries was too broad. The real remaining issues are that the public fixture API returns participant and evaluator-oriented values together, the room script uses semantic component/port identifiers and hardcodes the source vertex, and there is no actual B room → event recorder → trace export integration test.

The event recorder's strict payload-key validation does not prevent evaluator cues inside permitted string fields such as observation `content`. Trace export revalidates serialization and chronology but does not semantically redact content. The participant event producer must use an allowlist and participant-visible identifiers; do not rely on the serializer to remove secrets.

Decision: introduce a participant-only room definition and have HeldOutRoom consume only that value. Keep the combined fixture solely as explicitly public, non-blind regression data. True blind evaluator ground truth remains outside this public repository and participant build. A test-only sentinel should be introduced at the evaluator/test harness boundary, then the actual room/recording/export path should prove it is absent from room state, event payloads, and parsed exported JSON.

Session 93 changed documentation only. No local tests or CI were run. Run #231 remains the latest directly rechecked relevant Actions run: 405/0 on SHA 6f8e8ee, not current HEAD 96b6dc1. See [Session 93 devlog](../../devlog/2026-12-23-session-93.md).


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



### Session 95 — Participant boundary source audit (2026-12-23)

**Question.** Does the Session 94 participant definition prevent evaluator information from entering the participant runtime and exported trace?

**Verified source facts.** `HeldOutTransferFixture.build_participant_definition()` calls `build()`, then returns the original graph object, physical-node dictionary and semantic source vertex. It omits the target component/port, decoy vertex and free-cable component/port keys from the returned Dictionary, but it does not remap graph component IDs or port IDs. `HeldOutRoom` retains semantic IDs in `PORT_POSITIONS`, `LABELS`, and the source vertex. `SessionEventRecorder.EVENT_PAYLOAD_KEYS` constrains payload field names; however, `observation_exposed.content` is only checked for presence, not restricted to a participant-visible value or even a String. `SessionTraceStore.export_trace()` validates recorder structure and round-trip consistency, not semantic leakage in arbitrary content.

**Hypothesis.** A true participant/evaluator boundary requires two independent constructions: an opaque participant graph and a separate evaluator fixture. It also requires producer-side event projection; a schema allowlist alone cannot decide whether free-form text contains evaluator cues.

**Alternatives.** (1) Rename semantic IDs while reusing the same graph — insufficient because topology metadata and code still expose the mapping. (2) Hide keys from the participant Dictionary while sharing the evaluator graph — current Session 94 approach; useful API minimization but not a secrecy boundary. (3) Build a new graph from an explicit participant-safe component/port mapping and keep expected target/decoy answers only in a separate evaluator fixture — selected for next implementation.

**Decision/rationale.** Do not claim evaluator secrecy. The repository is public and the B-room ground truth is currently embedded in public fixture/source code; no code-only refactor can make public ground truth secret. Treat opaque IDs as reducing semantic cues and coupling, not as cryptographic confidentiality. Real evaluator answers must remain outside the public repository and participant build for a blind study.

**CI evidence.** [Run #236](https://github.com/airanpaku-commits/main/actions/runs/51175366316), job `158055634903`, verifies code/test SHA `f7ca64c357784f06db50ed29f9c9fa718cee6fb6`: all eight steps succeeded; decoded Godot 4.4.1 log length 56,737 characters; **410 passed / 0 failed**. One JSON parse diagnostic belongs to the deliberate malformed-file trace-discovery fixture. No GDScript `SCRIPT ERROR` occurred in the domain-test output. Run #236 does not verify documentation HEAD `b2825f4`. Earlier Run #232 on `2a2a5bb` failed because the room referenced a static method not yet present; its printed 393/0 is invalid as a pass because script-error detection failed the job.

**Changes/steps.** Source and workflow audit only; no runtime/test files changed. Current HEAD confirmed as `b2825f43f69da3f9f3f4e6addddc2f7ba6dd5884`; its push-run lookup returned no Actions run.

**Negative result/limitations.** Current recorder accepts arbitrary observation content and can therefore serialize evaluator cues if a producer supplies them. Existing export structural validation does not mitigate that. Current B-room still bypasses the consented recording lifecycle. No human evidence of transfer, causal understanding, novelty or enjoyment.

**Next step.** Implement a separately constructed opaque participant graph and a B-room → consent-gated producer → recorder → JSON export path. Use an evaluator-only sentinel in tests, parse the exported JSON and assert the sentinel is absent while participant-visible observation text and ordered action outcomes remain present. Keep real answer keys external to this public repository.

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

Source inspection found that `HeldOutTransferFixture.build_participant_definition()` calls evaluator-oriented `build()` and returns its graph and physical-node map unchanged. The graph still contains semantic IDs (`source_block`, `junction`, `decoy_resonator`, `transfer_cable`, `suspended_plate`); `HeldOutRoom` uses these for labels, layout and drawing. The room does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`; drag and strike actions do not emit participant events. The producer's caller-supplied neutral ID/intensity does not prove that the exact value was rendered.

**Decision:** do not wire the producer to the current room yet. Independently construct a participant graph from neutral declarations and an explicit internal-vertex → participant-ID projection. Keep evaluator graph and expected outcomes separate. Rendering and event capture must consume the same participant projection. This reduces semantic cues, not source-level secrecy; blind answers must remain outside the public repository and participant package.

Required invariants: independent graph objects; rendered and emitted IDs all allowlisted; graph behavior/revisions preserved; observation events derived from the exact display model; explicit ordering for accepted/rejected/cancelled actions; decoy/target labels absent from participant stream.

[Run #243](https://github.com/airanpaku-commits/main/actions/runs/51218110642) verifies code/test SHA `7150ff24da2b832bc9548609b3dbf12ab34c771d`: all eight steps succeeded; decoded Godot 4.4.1 log **420 passed / 0 failed**. The malformed-JSON diagnostic is expected from a negative fixture; no actual GDScript parse/runtime script error was observed. A Node.js 20 deprecation warning appeared during cleanup. Documentation HEAD has no returned push run. No runtime integration or new test was added in Session 98. See [Session 98 devlog](../../devlog/2026-12-23-session-98.md).


## Session 99 — Independent participant graph B (2026-12-23)

The participant definition now constructs a new `PortTopologyGraph` directly from neutral declarations instead of calling the evaluator fixture builder. It uses `object_01`–`object_05` and neutral port names; the evaluator-facing `build()` retains semantic IDs for regression analysis. The room's position map, labels and transfer endpoint now use the participant IDs. Tests assert graph-instance independence and that evaluator-semantic component IDs are absent from the participant graph, while the room's target/decoy intervention checks now address opaque IDs.

This is cue minimization, not secrecy. Public source and topology remain inspectable. The participant graph currently duplicates the fixture declaration manually; topology equivalence is not yet proven by an automated isomorphism test. The room still does not emit real events through ParticipantEventProducer or the consented recording lifecycle.

Implementation commits: `d98467e` (independent graph), `bcec561` (neutral room projection identifiers), `3e0de7b` (regression assertions). [Session 99 devlog](../../devlog/2026-12-23-session-99.md).

Pre-change [Run #246](https://github.com/airanpaku-commits/main/actions/runs/51227718608) verifies only prior HEAD `1a7e5b2`: all eight steps succeeded; decoded Godot 4.4.1 log **420 passed / 0 failed**. The push lookup for `3e0de7b` returned no run when this note was written. No test count is claimed for Session 99 until a run for its code/test SHA is inspected.


### Session 99 CI follow-up — verified code/test result

[Run #249](https://github.com/airanpaku-commits/main/actions/runs/51237254052), job `test` ID `158264795849`, verifies test commit `3e0de7b40882d84c33d22ecaad6fde3542f7c1d3`. All eight steps succeeded: Set up job, Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, Post Checkout, Complete job. Decoded log length: 58,208 characters. Godot 4.4.1. Final summary: **423 passed / 0 failed**. New assertions for participant-only definition, neutral identifiers and absence of evaluator-semantic IDs appear as PASS lines. No actual GDScript parse/runtime error was found; the only SCRIPT ERROR string is in the workflow shell guard's grep expression. The malformed-JSON diagnostic remains an expected negative trace-discovery fixture and its validation tests pass.

Two intermediate push runs are retained as real failures, not hidden:
- [Run #247](https://github.com/airanpaku-commits/main/actions/runs/51237212339), testing the fixture-only commit, reached domain tests and reported **416 passed / 4 failed** because the evaluator-facing room/tests still addressed semantic IDs after the participant builder had switched to opaque IDs.
- [Run #248](https://github.com/airanpaku-commits/main/actions/runs/51237233231), testing the room update before the test update, had the same four stale test expectations (**416/4**).
- Updating the room regression expectations in `3e0de7b` produced Run #249 at **423/0**. No production behavior was reverted; the failures exposed staged cross-file compatibility during the three sequential pushes.

Run #249 verifies the code/test SHA, not subsequent documentation commits. Latest documentation-triggered Run #250 was still in progress at the time of this entry; no conclusion is claimed for it.

## 2026-12-23 — Session 100: participant/evaluator topology equivalence

The participant fixture is independently constructed with neutral component and port IDs. Independence avoids sharing the evaluator graph but introduces a drift risk because both declarations are manually maintained. Added a test-only explicit mapping and regression assertions for:
- component/port count and port compatibility/capacity data;
- mapped internal-link endpoints and coupling values;
- mapped external-attachment endpoints and coupling values;
- projected edge count and physical-node coverage.

This is a structural fixture-equivalence check, not a proof of equal response under all interventions and not a confidentiality boundary. It deliberately keeps evaluator identifiers out of the participant graph.

Commit: `91ed05ca82c7929cdfde1712c8acb39d542a4cba`. Run #252 was queued at documentation time; no result is claimed. The latest previously decoded baseline, Run #251, reports **423 passed / 0 failed** on an earlier SHA. See [Session 100 devlog](../../devlog/2026-12-23-session-100.md).

Next validation: compare deterministic strike/reattachment observations across mapped fixtures. After structural/behavioral equivalence is established, use a single participant projection for rendering and event production, then exercise consented live-room recording and parsed JSON export with an evaluator-only sentinel.

### Session 100 CI failure and focused correction

Run #252 [failed](https://github.com/airanpaku-commits/main/actions/runs/51246667877), job `test` ID `158295798398`, on test commit `91ed05ca82c7929cdfde1712c8acb39d542a4cba`. All setup/import/smoke steps succeeded; the domain-test step failed during script loading. Decoded 22,788-character log identifies two strict-typing parse errors: Godot could not infer the types of `components_equivalent` and `attachments_equivalent`. The job's exit code was 1; **no test summary was produced and zero tests are counted as passing for this commit**. This was a test-code typing defect, not a failed topology assertion.

Focused correction commit `a749f5b819ef0b4060b72df9438b9c254226f9c7` explicitly annotates both variables as `bool`. Its commit-scoped push lookup had not returned a run at the time of this update. The correction is therefore **not yet CI-verified**. The earlier 423/0 baseline remains unrelated to this test addition.

### Session 100 verification checkpoint (2026-12-23 04:26Z)

The corrected test commit `a749f5b819ef0b4060b72df9438b9c254226f9c7` now has [Run #254](https://github.com/airanpaku-commits/main/actions/runs/51246795984), ID `51246795984`. Its job `test` ID `158296212014` is in progress. At the latest step inspection, Set up job had succeeded and Checkout was in progress; Install Godot, import, smoke test and domain tests had not yet completed. No decoded log was available, so no result or count is claimed. Current documentation HEAD is `b162013626770f6f2f6f73b1b28433284ba75b55`; Run #254 tests the corrected code/test commit, not these later documentation-only commits.



## 2026-12-23 — Session 100 behavioral equivalence follow-up

Added a deterministic behavioral comparison after the structural mapping test. The same mapped target connection is applied to evaluator and participant graphs; each graph is projected and adapted through the shared PortVibrationAdapter; a strike from the mapped source is run through the same VibrationExperiment. The regression maps each evaluator port ID to its participant counterpart and compares per-port detection and qualitative intensity.

[Run #257](https://github.com/airanpaku-commits/main/actions/runs/51256006210) verifies test SHA d4c7dff8d7b86d4276ac680c8698ecf31ac1f107. All eight job steps succeeded; decoded Godot 4.4.1 log: **431 passed / 0 failed**. New intervention and mapped-observation assertions passed. This is one deterministic behavioral equivalence case, not proof over all interventions or a calibrated physical model. The heuristic vibration model and illustrative physical parameters remain limitations.

Session 100's earlier test commit 91ed05c failed Runs #252/#253 because GDScript could not infer two boolean variables; no tests were counted for those parse-failing commits. Explicit bool annotations in a749f5b were verified by Run #254 and subsequent documentation runs #255/#256 at **427/0**. Run #257 verifies the new behavioral comparison. Node.js 20 deprecation warning remains in workflow cleanup; malformed-JSON diagnostic is emitted by an expected negative trace-store fixture.

Next: compare a rejected/wrong-port intervention and snapshot invariance across mapped graphs, then connect the participant room to the consented event producer and real JSON export path. Human transfer evidence remains absent.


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


## Session 102 — Participant recording integration audit (2026-12-23)

Audit correction: the consent lifecycle, append-only recorder, participant event producer, local trace store, JSON load/export/delete and their unit-level validation already exist in the repository. The remaining integration gap is narrower: the live `HeldOutRoom` drag/strike/render path does not yet use `ParticipantEventProducer` or a consented `SessionRecordingSession`, and no end-to-end scene test proves that the exported trace matches what the participant actually saw. Do not rebuild the existing recorder/store. Next: define one neutral participant projection consumed by both rendering and event production, then connect the room lifecycle and test consent → intervention → strike → visible observation → JSON export/parse with an evaluator-only sentinel absent.

No runtime change or new test was made in Session 102. Existing Run #259 (code/test commit `57a7b68`) and Run #261 (documentation commit `9fcc586`) both show Godot 4.4.1 **435 passed / 0 failed**, all eight job steps successful, with decoded logs. Current main HEAD at audit time is `c609020`, later than both run SHAs; it is not directly covered. See [Session 102](../../devlog/2026-12-23-session-102.md).


## Session 103 — verified CI and live participant-room boundary (2026-12-23)

Run #262 verifies the exact starting HEAD `560f485902a889d757bc5d27b2d392ed7e8809cb`. Job `test` ID `158391248750` completed successfully; all eight steps succeeded (setup, checkout, Godot install, import, main-scene smoke test, domain tests, checkout cleanup, complete job). Decoded Godot 4.4.1 log length: 59,552 characters. Final summary: **435 passed / 0 failed**. Run: https://github.com/airanpaku-commits/main/actions/runs/51275802872.

The log contains an `ERROR: Parse JSON failed. Error at line 0: Expected key` from the deliberately malformed `corrupt.json` trace-store discovery fixture. Subsequent assertions pass and verify malformed-file handling; this is expected negative-fixture output, not a GDScript parse error or failed test. Cleanup also warns that `actions/checkout@v4` targets Node.js 20 and is being forced onto Node.js 24. It did not fail this run.

A fresh source inspection confirms the live HeldOutRoom still does not connect its drag/strike/render handlers to ParticipantEventProducer or SessionRecordingSession. The producer, consent lifecycle, recorder and trace store/export primitives already exist and are unit-tested; the remaining gap is live scene integration and evidence that the exported trace matches participant-exposed state.

No runtime code or tests changed in Session 103. This is an honest no-implementation-progress checkpoint. Next: introduce one participant-safe projection as the shared source for rendering and event production; wire consent, drag attempt/resolution, displayed observation and explicit export; add a scene-level JSON round-trip test with an evaluator-only sentinel absent. Do not add a detached DTO that the renderer does not consume.

Current engine maintenance fact checked 2026-12-23: Godot 4.8 stable was released 2026-12-10 and is supported; official policy marks 4.4 no longer supported. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html. CI remains pinned to 4.4.1 pending an explicit compatibility run; no migration was made.


## Session 104 — Participant projection integration decision (2026-12-23)

The latest repository-wide Actions result is [Run #263](https://github.com/airanpaku-commits/main/actions/runs/51287226879), testing parent SHA `28c80b456f67bf5c8d30b3f7c61251ec043a73d3`. Its job completed all eight steps; decoded Godot 4.4.1 log: **435 passed / 0 failed**. Current documentation HEAD `7b9c9f7a3f0d9712377fc58b768b48c6103cf0a6` is not the tested SHA.

The remaining participant trace integration is not a recorder/storage problem. `ParticipantEventProducer`, `SessionRecordingSession`, `SessionEventRecorder` and `SessionTraceStore` already exist. The live `HeldOutRoom` does not use them. Introduce a single participant-safe projection that both `_draw()` and the event producer consume. Keep it limited to neutral object IDs, participant-visible labels/geometry, typed action outcomes and the exact qualitative observations shown. Never pass raw evaluator fixtures, semantic roles or arbitrary text into the producer. Recording requires explicit consent; export requires separate explicit consent. This is an application boundary, not a security sandbox.

No runtime or test changes were made in Session 104. Next verification must exercise a real room reattachment and strike through the consented producer, export and parse the JSON, compare recorded observations with the displayed projection, and assert an evaluator-only sentinel is absent. Include denied-consent, cancellation and rejected-reattachment negative cases. No human experience claim is supported yet. See [Session 104](../../devlog/2026-12-23-session-104.md).


## 2026-12-23 — Participant projection integration gate

Source audit confirms the participant-safe projection is not yet implemented. `HeldOutRoom.render_projection` is the graph's topology projection and remains the direct input to drawing; it is not a privacy-constrained DTO. `ParticipantEventProducer`, `SessionRecordingSession`, schema-v3 recorder and `SessionTraceStore` exist, but the held-out room neither starts a consented session nor records committed drag/strike events. The next implementation must make a typed allowlisted projection the shared source for rendering and recording. It must exclude raw model amplitudes, fixture dictionaries, evaluator-only IDs/labels and unshown rejection reasons. Record committed actions and observations, not pointer-motion streams by default. Consent to recording and consent to export remain separate. A same-process projection is an application boundary, not a sandbox. See [Session 105](../../devlog/2026-12-23-session-105.md).


# Session 106 — participant-safe projection as the renderer source (2026-12-23)

## Question and hypothesis
Can the held-out room render from a deliberately narrow participant DTO rather than directly from the graph topology projection? If rendering consumes only that DTO, the application has an explicit field allowlist and a concrete boundary to share later with event production.

Hypothesis: a projection containing neutral object/port IDs, visible labels, positions, edge endpoints/kind, and graph revision is sufficient for current rendering and hit testing. Graph capacities, compatibility classes, coupling, edge IDs, physical parameters, evaluator labels and arbitrary fixture fields are unnecessary for participant presentation.

## Verified starting facts
- Repository HEAD before this change: `c9ab08d7aec45bde7cf3b1a133636a783f3bbe6e`.
- Run #265 tests that exact SHA. Job `test` ID `158505839163`, all eight job steps completed successfully. Decoded log length 59,479 characters; Godot 4.4.1; **435 passed / 0 failed**.
- Existing `HeldOutRoom._draw()` and `_nearest_port()` read `render_projection` directly. The graph projection contains component/port identities and edges with coupling and edge IDs.
- Existing `ParticipantEventProducer` allowlists neutral action/object vocabulary but is not connected to the live room.
- Repository metadata confirms Issues=0, PRs=0, Discussions disabled.

## Decision and alternatives
Implemented a small typed-by-contract allowlist builder, `ParticipantProjection`, and changed the held-out room's drawing and port hit-testing to consume it. Kept the full graph projection for the vibration adapter and model operations; it is not passed to participant rendering.
Rejected a detached DTO that was not consumed by the renderer. Also rejected copying all graph fields and then deleting selected keys: the builder constructs fresh dictionaries with only approved fields.

## Exact changes
- Added `scripts/participant_projection.gd`.
- Projection validates neutral object IDs, allowed port IDs, canonical JSON vertex keys, visible label/Vector2 geometry, edge endpoints/kinds, and non-negative graph revision.
- Output nodes contain only `object_id`, `port_id`, `label`, `position`.
- Output edges contain only `a`, `b`, `kind`; coupling and graph-owned edge IDs are omitted.
- `HeldOutRoom._draw()`, preview targeting and `_nearest_port()` now read the participant projection.
- Added tests for eight-port coverage, revision agreement, absence of capacity/compatibility/coupling/edge identity fields, and removal of an injected evaluator-only sentinel.

## Test and CI results
The pre-change baseline is Run #265: **435 passed / 0 failed**. No post-change Actions run has been observed at the time this entry is authored. The new assertions are not claimed as passed until the new job steps and decoded log are inspected.

## Limitations and unresolved questions
- This is an application-level projection boundary, not a sandbox against arbitrary code in the same process or repository.
- The participant and evaluator fixtures remain in the public repository; this does not conceal the evaluator answer key from a determined reader.
- Event production still does not consume this projection. Consent UI, elapsed-time source, committed drag/strike event lifecycle, and live JSON export round-trip remain unintegrated.
- A strike's raw model result still exists in the room method return value for tests; the UI only renders qualitative categories. A future UI/controller boundary must avoid exposing raw results to participant-facing code.
- The fixed participant ID/port allowlists will need an explicit versioning strategy if the participant world becomes data-generated.

## Next step
Connect event production to committed participant actions and displayed observations, deriving event fields from the same neutral identities and qualitative categories held by the projection. Then add consent-gated room-level JSON export/reload with an evaluator-only sentinel. Do not claim human discoverability or transfer until a pilot is run.

## External facts
Godot 4.8 is currently stable (released 2026-12-10) and the official release policy marks 4.8/4.7 supported; 4.4 is no longer supported. CI remains pinned to 4.4.1; no engine migration was made. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


## 2026-12-23 — Session 107: Session 106 verification

[Run #266](https://github.com/airanpaku-commits/main/actions/runs/51320454890) verifies exact runtime commit `9ab14c5a163fd1791d9b9fb5e67ed4638f5e1b6b`. Job `test` (ID `158542032550`) completed successfully. All eight steps succeeded: setup, checkout, Godot installation, project import, main-scene smoke test, domain tests, post-checkout cleanup and job completion. The decoded 60,264-character Godot 4.4.1 log reports **441 passed / 0 failed**. The six new ParticipantProjection assertions passed. An `ERROR: Parse JSON failed` line is expected from a malformed-input negative-path test; subsequent assertions confirm safe discovery behavior, and the workflow script-error guard did not trigger.

The successful run closes Session 106's pending CI check. It verifies application-level participant DTO construction and renderer/hit-test consumption, not a security sandbox. Evaluator fixtures remain in the public repository. The live HeldOutRoom still does not call ParticipantEventProducer for committed drag/strike actions; recording consent and export are not integrated into that scene. No human usability, transfer, novelty or enjoyment evidence exists. Next: wire consent-gated committed actions and qualitative observations to the existing producer, then test trace/display parity and JSON export/reload.


## Session 108 — live recording integration audit (2026-12-23)

Run #266 verifies runtime commit `9ab14c5a163fd1791d9b9fb5e67ed4638f5e1b6b`: all eight workflow steps succeeded; decoded Godot 4.4.1 log reports **441 passed / 0 failed**. Current documentation HEAD `c71e456` has no commit-scoped push/schedule run and is not covered by that result.

Source inspection confirms `ParticipantProjection` is consumed by `HeldOutRoom._draw()`, preview targeting and port hit-testing. However, `HeldOutRoom` still does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`; live drag/release and Space strike do not produce participant events. The producer and schema-v3 recorder are existing tested infrastructure, not a missing subsystem. The room also has no explicit consent or export UI.

Two integration details must be addressed before wiring: (1) projection allows neutral object IDs 01–05 while producer accepts 01–08; define one shared/versioned vocabulary rather than silently broadening either side; (2) `strike()` returns raw model observations while the UI displays qualitative categories, so the participant-facing controller must record and expose only the exact categorical observations shown. Recording consent and export consent remain separate. A keyboard shortcut alone is not adequate consent UX.

No runtime or test code changed in Session 108. Next: implement a visible consent/export lifecycle and a room-level controller; test denied consent, committed reattachment, rejected target, cancelled drag, strike/display parity, separate export consent, JSON reload and evaluator-sentinel exclusion. Do not claim human discoverability, causal understanding or transfer without a participant pilot.

Godot 4.8 stable was released 2026-12-10 and the official policy now marks 4.4 unsupported; CI remains on 4.4.1 pending a separately verified migration. Sources: https://godotengine.org/download/archive/ and https://docs.godotengine.org/en/stable/about/release_policy.html.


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


## Session 111 — cancellation is not target rejection (2026-12-24)

The participant event vocabulary now distinguishes a participant-cancelled cable action from a rejected target attachment. `cancelled` was added to ParticipantEventProducer.ALLOWED_REJECTIONS, with two tests asserting a consented attempt can resolve as cancelled and that the trace retains that exact category. Runtime commit `3733247`; test commit `451187a`. Run #274 (ID `51381600340`) was queued for the exact test SHA; test status and count remain unverified until decoded logs are inspected. The live HeldOutRoom is still not connected to SessionRecordingSession/ParticipantEventProducer. Its Escape and outside-release paths call cancel_hold without recording. Existing lifecycle and trace-store tests already cover consent denial and separate export consent; next work is UI and scene integration, not another recorder implementation. See [Session 111](../../devlog/2026-12-24-session-111.md).


### Session 111 CI result — verified

Run #274 (ID `51381600340`) verifies exact test commit `451187a4b487fbf34734d5647a508ed121240343`. Job `158752518837`, all eight steps successful; decoded Godot 4.4.1 log length 60,790 characters; **446 passed / 0 failed**. Both cancellation assertions are explicit PASS lines. The known malformed-JSON trace-discovery fixture emits its expected parser diagnostic; no GDScript parse/runtime error caused failure. A Node.js 20 deprecation warning from checkout is non-fatal. This result does not cover later documentation-only commits. See [Session 111](../../devlog/2026-12-24-session-111.md).


## Session 112 — consent integration audit (2026-12-24)

Session 112 performed a source/CI audit and made no runtime change. HeldOutRoom currently uses direct Node2D drawing and handles mouse drag, Escape/outside cancellation and Space strike, but does not instantiate SessionRecordingSession or ParticipantEventProducer. Existing lifecycle/producer/trace-store primitives already enforce consent and separate export consent and have unit coverage. The missing work is a complete scene integration: visible opt-in/decline before recorder creation; attempt plus accepted/rejected/cancelled resolution capture on every terminal path; recording only qualitative categories actually displayed; and a separate export-consent action. A disconnected consent widget or automatic recording was rejected as insufficient. No tests were run in this session. The last verified code test remains Run #274 for exact SHA 451187a: all eight steps succeeded and decoded Godot 4.4.1 log reports 446 passed / 0 failed. The intentional malformed-JSON fixture emits its expected parser diagnostic; checkout Node.js warning is non-fatal. Run: https://github.com/airanpaku-commits/main/actions/runs/51381600340. See [Session 112 devlog](../devlog/2026-12-24-session-112.md) (root README path: devlog/2026-12-24-session-112.md).


## Session 113 — live recording contract audit (2026-12-24)

The source audit identified ordering and minimization constraints that the room integration must preserve:

- `SessionRecordingSession.start` requires explicit true consent and a `session_started` payload with `build`, `initial_world_revision`, and `topology_fingerprint`.
- `record_action_attempt` returns the event; its global `sequence` is the only safe reference for the later resolution. Resolution must point to an earlier unresolved attempt.
- Event elapsed time is monotonic across the complete session, including start, actions and observations. Use one session-relative monotonic clock.
- `strike()` currently returns raw model output while the participant sees only Japanese qualitative labels. Build a separate allowlisted observation list from the same mapping used for rendering, and record only after assigning the visible text. Never serialize raw result/fixture dictionaries.
- `cancelled` is accepted by the producer but is still not emitted by HeldOutRoom.

No runtime or test change was made. The last verified CI remains Run #274 for exact SHA `451187a4b487fbf34734d5647a508ed121240343`: all eight steps succeeded; decoded Godot 4.4.1 log reports **446 passed / 0 failed**. Run #274 does not cover current documentation HEAD. Full evidence and next-step contract: [Session 113 devlog](../../devlog/2026-12-24-session-113.md).

Fingerprint design remains unresolved. Do not hash the full evaluator graph projection by default; define deterministic canonical serialization over the approved participant projection only. No human evidence exists for discovery or transfer.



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
Re-fetched Run #274 for exact code/test SHA `451187a4b487fbf34734d5647a508ed121240343`: all eight steps succeeded and decoded Godot 4.4.1 log reports **446 passed / 0 failed**. Current documentation HEAD `c3c908c` has no matching push run; repository-wide latest Actions enumeration is unavailable through the connected tools. Source audit confirms that `HeldOutRoom` still does not instantiate the consented recording session or event producer. Participant projection, producer allowlist and recording lifecycle are separately tested primitives; live drag/strike capture, UI consent and end-to-end trace reload remain absent. No runtime/test change was made. Next: canonical, versioned fingerprint over participant projection only plus a room-owned adapter preserving attempt identity, typed terminal outcomes and a shared displayed-observation projection. Full audit: [Session 115 devlog](../../devlog/2026-12-24-session-115.md).


## Session 116 — canonical participant fingerprint (2026-12-24)

### Question and hypothesis
Can session metadata identify the visible participant world deterministically without hashing evaluator-only fixture data? A canonical projection-only digest should remain stable under dictionary insertion-order changes and change when the visible revision changes.

### Verified facts and decision
The participant projection is an allowlisted DTO containing neutral node/port IDs, visible labels and positions, edge endpoints/kinds, and revision. Implemented a versioned SHA-256 digest over this DTO only. Nodes are sorted by neutral vertex key; edges are sorted by canonical tuple. The digest includes revision and visible geometry/labels. Outer evaluator-only fields are ignored because they are not part of the function's input contract. This does not provide anonymity, cryptographic authenticity, or causal-equivalence proof.

### Alternatives
- Hash the evaluator graph or full fixture: rejected because it risks leaking hidden semantics/physics metadata.
- Hash only edge topology: rejected because the participant-visible arrangement and labels are part of the presented world.
- Use unversioned JSON hash: rejected because future canonicalization changes need an explicit contract version.

### Exact changes
- Added `scripts/participant_projection_fingerprint.gd` with `participant-projection-v1` SHA-256 output.
- Added four tests: valid build, insertion-order/evaluator-field invariance, revision sensitivity, and invalid projection rejection.
- Runtime commit `d21af9defe8bc260046369ecc1088e0a36b42114`; test commit `7e8291eb126852996de275bc66a087467866f8d5`.

### Test/CI results
No local Godot runtime is available through this GitHub connector. Exact test-SHA CI lookup and decoded log verification are pending. Do not claim tests passed yet.

### Limitations and unresolved questions
- Fingerprint is not yet wired into `SessionRecordingSession.start` or `HeldOutRoom`.
- No room-owned event adapter, consent UI, export UI or live event capture exists.
- Float serialization stability across engine versions/platforms has not been established; version v1 is scoped to the current Godot JSON serialization contract.
- No human pilot; discoverability, causal understanding, transfer, novelty and enjoyment remain untested.

### Next step
Inspect CI for exact test SHA `7e8291eb126852996de275bc66a087467866f8d5`. If it passes, connect the fingerprint to a narrow room-owned adapter with one monotonic clock and typed drag terminal outcomes; keep consent UI and export as explicit, separate gates.

No paid AI API, external cost, public post, issue, PR, Discussion, reply or reaction was used.


### CI result — verified 2026-12-24

Run [#282](https://github.com/airanpaku-commits/main/actions/runs/51431001770) verifies exact test SHA `7e8291eb126852996de275bc66a087467866f8d5`. Job `test` ID `158923633126` completed successfully; all eight steps succeeded (setup, checkout, Godot install, import verification, main-scene smoke test, domain tests, checkout cleanup, completion). Decoded log length: 61,376 characters; Godot 4.4.1 summary: **450 passed / 0 failed**. All four fingerprint assertions are explicit PASS lines. The `SCRIPT ERROR:` text occurs in the workflow's grep command, not as a Godot diagnostic. The known malformed-JSON trace-discovery fixture emits its expected parser diagnostic; subsequent discovery assertions pass. Checkout Node.js 20 deprecation warning is non-fatal. This run verifies the exact runtime/test SHA, not later documentation-only commits.


## 2026-12-24 — Participant fingerprint: undirected edge canonicalization

TopologyGraph defines each physical attachment as an undirected edge. ParticipantProjection preserves the endpoint order supplied by the graph, so sorting edge tuples alone was insufficient: equivalent edges `[a,b]` and `[b,a]` could hash differently. Fingerprint v1 now lexically orders each neutral endpoint pair before sorting the edge list. A regression assertion reverses endpoints and expects the same digest. Runtime commit: `65257fd`; test commit: `7134c78`. Exact-SHA CI lookup returned no run at documentation time; no pass count is claimed. Directed relations, if ever introduced, require a distinct versioned contract. Float serialization stability and duplicate-edge policy remain unresolved. See [Session 117 devlog](../devlog/2026-12-24-session-117.md).


Run [#286](https://github.com/airanpaku-commits/main/actions/runs/51441544734) verifies exact test SHA `7134c787773aa23ef28e589e38458be685adaaeb`: all 8 job steps succeeded, decoded log 61,475 characters, endpoint-reversal assertion explicit PASS, **451 passed / 0 failed**. This does not cover subsequent documentation-only commits. See [Session 117](../devlog/2026-12-24-session-117.md).


### Engine compatibility watch — 2026-12-24

The official Godot site published **Godot 4.9 dev 1 on 2026-12-23**; it is a pre-release snapshot, not a stable migration target. Godot 4.8 remains the latest stable release (2026-12-10), and the current release policy lists 4.4 as end-of-life. Sources: [4.9 dev 1](https://godotengine.org/article/dev-snapshot-godot-4-9-dev-1/), [release archive](https://godotengine.org/download/archive/), [release policy](https://docs.godotengine.org/en/stable/about/release_policy.html). Decision: retain CI on 4.4.1 for reproducibility during this focused change; schedule a separate 4.8 compatibility branch/test before changing the baseline. Do not migrate to 4.9 dev snapshots.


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


## Session 121 — current HEAD CI boundary and research decision (2026-12-24)

Main now ends at `e00c6c15d2bf25f11e680c037b45238037cd01dc`; this documentation-only commit has no matching push workflow run. The latest verified runtime/source commit is `b3b27d8485a0cbf5bd46723792983f9cc9f66a20`, verified by Run #289 (`51464381962`): 8/8 job steps succeeded, decoded log 61,475 characters, Godot 4.4.1, **451 passed / 0 failed**. Do not attribute that result to e00c6c1.

Fresh official PMLR evidence confirms CausalGame (ICML 2026, PMLR 306, pp. 13726–13765; https://proceedings.mlr.press/v306/chen26l.html) evaluates LLM agents in 14 interactive causal-discovery settings. Its public README describes exploration with up to 10 deployments and one-shot evaluation on a 1,000-drone fleet (https://github.com/CausalGame/CausalGame/blob/main/README.md). Thus experimentation, causal discovery and held-out evaluation are not novel claims. The narrower human hypothesis—embodied player manipulation of physical topology followed by unaided transfer to a structurally changed topology—remains untested, not established novelty.

No runtime/test changes or local tests this session. Room-owned consent-gated recording adapter remains the next implementation priority. A controlled human pilot must measure transfer, causal explanation, intervention strategy, time-to-discovery and enjoyment, with a same-topology control and a shifted-topology transfer task. These are proposed metrics, not findings.

Feedback scan: zero issues (open/closed) and zero PRs (all states), so no issue/PR comments, reviews or inline threads were available. Discussions access is unavailable through the connector; enabled state/comments remain unverified. No replies/reactions.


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


## Session 123 — latest Actions and room recording seam (2026-12-24)

The repository-wide Actions list now identifies Run #294 (`51491296834`) as the latest run at inspection. It verifies code/test SHA `68e95b2d9c4c6474c9063caaa878683daea8113f` (8/8 steps, Godot 4.4.1, decoded log 62,628 chars, **458 passed / 0 failed**). The current main HEAD at inspection was `f85875d35078502f03617efd040fa694418b16ed`, a later devlog-only commit; it has no matching run. Run #294 was triggered by docs commit `2cb7a83`, but its test checkout is the same runtime/test tree as `68e95b2`. The workflow path filter excludes root/devlog-only changes.

Source audit confirms `HeldOutRoom` still does not instantiate `SessionRecordingSession` or `ParticipantEventProducer`. Strike display uses `ParticipantObservationPresentation`, but the result is not recorded. Drag begin/release/cancel is not recorded. Controller results expose free-form error strings rather than stable typed rejection categories. Existing producer/session unit tests pass but do not establish room integration. There is no visible room recording-consent UI or separate export UI. No runtime change was made; typed graph/controller outcomes must precede the room adapter so rejection categories are not guessed from strings. See [Session 123](../../devlog/2026-12-24-session-123.md).


## 2026-12-24 — Cable terminal resolution contract (Session 124)

### Contract

`PortTopologyGraph` is the source of topology rejection semantics. It returns a closed category vocabulary with its result:

- `invalid_target`: unknown component/port, invalid endpoint identity, or other target/reference failure (default).
- `incompatible`: endpoint compatibility classes differ.
- `capacity`: an endpoint capacity is exceeded.
- `occupied`: a duplicate physical attachment is attempted.

`CableInteractionController` normalizes terminal operations with `resolution_outcome`:

- `accepted` + `none` for a valid graph operation.
- `rejected` + the graph's category for a graph rejection.
- `cancelled` + `cancelled` for an explicit hold cancellation.

The category values are stable strings declared as constants, not a GDScript enum or a separately versioned persisted schema. Do not infer categories from `errors` text. If participant traces persist these values beyond this prototype, introduce an explicit schema version and validate unknown category handling during migration.

### Rationale and alternatives

Parsing error messages in HeldOutRoom was rejected because wording is not a stable machine contract. Reconstructing the reason in the controller was rejected because it duplicates graph invariants. Emitting the category at the graph validation branch keeps semantics with the authoritative rule and lets the controller add interaction-level outcome without reinterpreting it.

### Verification and negative results

[Run #300](https://github.com/airanpaku-commits/main/actions/runs/51508940983) verifies code/test SHA `477f1dd963d2330930d8be7ae8f91e43361e8df8`, Godot 4.4.1, all 8 steps, decoded log 63,782 chars, **468 passed / 0 failed**. Added assertions cover accepted, rejected-invalid-target, incompatible, capacity, occupied and cancelled outcomes. Run #298 failed 467/1 because the duplicate test fixture's source endpoint capacity was 1; Run #299 still failed after only receiver capacity was raised. Run #300 passed after both endpoints were given capacity 2, reaching the duplicate branch after capacity validation. Production validation order was not changed. See [Session 124 devlog](../../devlog/2026-12-24-session-124.md).

### Remaining integration work

HeldOutRoom still does not instantiate SessionRecordingSession/ParticipantEventProducer. The next room adapter must snapshot source component/port and attempt sequence before release clears held state; append one attempt and one resolution with the same sequence; preserve explicit cancellation; and feed the same ParticipantObservationPresentation DTO to both UI and observation_exposed. Recording consent must be visible and explicit. Export consent remains independent. Add room-level consent, drag/strike, JSON reload and evaluator-only sentinel tests before claiming live recording.


### Main-branch confirmation — Session 124

[Run #302](https://github.com/airanpaku-commits/main/actions/runs/51509071871) verifies code/test SHA `477f1dd963d2330930d8be7ae8f91e43361e8df8` after it was fast-forwarded to main. Job `159185832789`: all 8 steps successful, Godot 4.4.1, decoded log 63,549 chars, **468 passed / 0 failed**. The later documentation-only HEAD `887b58a` has no matching push run. Do not conflate exact code-tree CI with documentation HEAD verification. See [Session 124](../../devlog/2026-12-24-session-124.md).


Failure history correction: Run #301 on main for intermediate SHA `b6be29d` reproduced the duplicate/occupied fixture failure (467 passed / 1 failed; decoded log 63,717 chars). The final main SHA `477f1dd` passed in Run #302 (468/0). The intermediate failure remains part of the experiment record.


## 2026-12-24 — Live recording integration audit (Session 125)

The current HeldOutRoom source was re-read after Session 124. It still does not instantiate SessionRecordingSession or ParticipantEventProducer. Strike display uses ParticipantObservationPresentation, but no observation event is emitted. Drag begin/release/cancel changes controller and UI state only; no participant attempt/resolution pair is recorded. No room-level recording-consent UI or separate export-consent UI exists.

Run #302 (ID 51509071871), exact code/test SHA 477f1dd963d2330930d8be7ae8f91e43361e8df8, job 159185832789: all eight steps succeeded; decoded Godot 4.4.1 log 63,549 chars; final **468 passed / 0 failed**. The log explicitly confirms consent/session unit tests and ParticipantEventProducer unit tests, but these do not prove Room integration. The current documentation HEAD 0bb890e has no matching push run and is not claimed as tested.

No runtime change was made. Guessed paths for session/producer source retrieval returned 404, so their exact constructor and event payload contracts remain unresolved. Decision: inspect the real source paths and APIs before wiring Room; do not invent integration contracts or infer success from isolated unit tests.

Next: locate SessionRecordingSession, ParticipantEventProducer, recorder, trace persistence, and export-consent source files; then add a Room-owned consent gate, source/attempt snapshot before release, same-sequence attempt/resolution pair, and the exact displayed qualitative DTO as observation event. Test denied consent, accepted/rejected/cancelled drag, strike/display parity, JSON reload, evaluator-sentinel exclusion, and separate export consent. Human transfer/discovery remains untested.


## 2026-12-24 — Session 126: Room recording API contract audit

The exact source paths are now confirmed: `held_out_room.gd`, `participant_event_producer.gd`, `session_recording_session.gd`, and `session_event_recorder.gd` under `prototypes/exp-001-godot/scripts/`. This supersedes Session 125's path-resolution limitation.

`SessionRecordingSession.start(consent, session_id, phase, start_payload)` requires affirmative recording consent before creating an active recorder. `ParticipantEventProducer` accepts only neutral intents (`reattach_cable`, `strike`) and neutral object IDs (`object_01`–`object_05`); it records attempts, resolutions and qualitative observations. Cancellation uses rejection category `cancelled`. The recorder's initial event requires `build`, `initial_world_revision`, and `topology_fingerprint`.

A direct source audit confirms `HeldOutRoom` still does not instantiate either class. Drag begin/release/cancel remains unrecorded; `strike()` displays a validated qualitative presentation but does not emit `observation_exposed`. Therefore the API contracts exist, but live integration does not.

[Run #306](https://github.com/airanpaku-commits/main/actions/runs/51517573542), SHA `d5f25855cc2197cb06aadd1fdc18951672f2f2a5`, job `159213434465`: all 8 steps succeeded, decoded log 63,543 characters, Godot 4.4.1, **468 passed / 0 failed**. The tested code tree matches `477f1dd`; current documentation HEAD `b9d6c2d` is later and not independently tested. Run #301's 467/1 duplicate-attachment fixture failure was corrected in `477f1dd` by raising the fixture endpoint capacity from 1 to 2; Run #302 and #306 verify 468/0. The production validation order was retained.

No runtime change or local test was made in Session 126. Next: add visible affirmative recording consent in HeldOutRoom, instantiate Session and Producer only after consent, snapshot source identity before release clears held state, pair attempt/resolution by the returned sequence, and record the exact same qualitative DTO used by the UI. Test denied consent, accepted/rejected/cancelled drag, display/observation parity, JSON reload and evaluator-only sentinel exclusion. Export consent remains independent.


## Session 127 — Consent-gated live Room recording (2026-12-24)

HeldOutRoom now presents an explicit Y/N recording choice before accepting gameplay input. Y starts SessionRecordingSession and ParticipantEventProducer using the participant projection revision and canonical fingerprint; N permits unrecorded play without creating a recorder. Drag release/cancel emits a paired attempt/resolution using the controller's typed outcome. Strike records only the neutral ID and qualitative intensity from the same ParticipantObservationPresentation DTO used for displayed text. The initial trace contains the participant projection fingerprint, not evaluator topology.

Room integration tests cover no decision, declined consent, affirmative consent, rejected drag, cancelled drag, strike observation capture, evaluator/raw-physics exclusion and JSON round-trip. They do not yet cover an accepted Room-level drag. Attempt and resolution are appended together at completion; pickup-time timestamping remains a follow-up. Trace remains in memory; no automatic save/export was added. TraceStore export still independently requires explicit consent.

Run #309, exact SHA 5fc862f0e657d53c66fa924a6462fcc3e5b6e8e9, job 159271904310: all 8 steps successful, Godot 4.4.1, decoded log 65,010 characters, 483 passed / 0 failed. No local Godot run was performed. Expected malformed-JSON negative fixtures emitted parser diagnostics. CI: https://github.com/airanpaku-commits/main/actions/runs/51535570616

Limitations: no accepted Room-level drag test yet; attempt elapsed time is completion-time rather than pickup-time; no Room persistence/export UI; no human pilot. Next: correct pickup timestamp, test accepted drag, then implement participant-visible export while preserving separate explicit export consent. Human causal understanding and transfer remain untested.


## Session 128 — 2026-12-24

Session 128: attempt elapsed time is captured at pointer-down; Room tests now exercise accepted object_04/port_02 to object_05/contact attachment, rejected drag and cancellation. Exact test SHA 0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9. No CI result is claimed until its job log is inspected. See [Session 128](../../devlog/2026-12-24-session-128.md).


## Session 128 CI confirmation

Session 128 CI: [Run #312](https://github.com/airanpaku-commits/main/actions/runs/51545190933) verifies exact code/test SHA `0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9a`; all 8 steps succeeded, Godot 4.4.1, decoded log 65,378 chars, **487 passed / 0 failed**. Accepted Room attachment, topology mutation, all three resolution outcomes and pickup timestamp are explicitly PASS. Expected malformed-JSON negative fixtures emitted parser errors; suite completed successfully. Docs-only commits after test SHA are not covered.


## Session 129 — 2026-12-24: export destination and experience boundary

The exact Session 128 code/test SHA `0b6cb9834a5f7836aa49c8c26cdfadcda42c2d9a` is verified by [Run #312](https://github.com/airanpaku-commits/main/actions/runs/51545190933): job `159303482413`, 8/8 steps successful, Godot 4.4.1, decoded log 65,378 chars, **487 passed / 0 failed**. Explicit log assertions cover separate export consent and participant-only export serialization, but no UI/destination adapter is covered.

Platform audit: `project.godot` does not declare desktop/Web deployment. Godot 4.4 FileDialog supports save-file mode and filesystem access; stable documentation warns that sandboxed Web builds cannot use FileDialog to access the host filesystem. Do not implement a desktop picker as a universal bridge. Select a platform-specific destination adapter only after target declaration. Keep export consent independent from recording and local-save consent.

Research audit: DiG-bench (2026-08-12; 70 discovery games, 21 public/49 private, all human-solved by at least one first-attempt participant) is direct overlap with broad interactive hidden-rule discovery. Narrow the candidate experience to embodied causal intervention, qualitative consequence, and unaided transfer to a non-isomorphic topology. This is a research distinction, not a novelty result. Human causal understanding, transfer, agency and enjoyment remain untested.

No runtime code or tests changed in Session 129. No local tests ran. No new CI count is claimed for documentation changes. Full decision trail and source links: [Session 129 Devlog](../../devlog/2026-12-24-session-129.md).


## 2026-12-24 — Session 130: verified repository baseline

The exact main HEAD at the start of Session 130, `32d6c081059c4fecbebe20932a1b1b8cbb3fb2f4`, is covered by [Actions Run #315](https://github.com/airanpaku-commits/main/actions/runs/51555068219). The decoded Godot 4.4.1 job log is 65,299 characters and reports **487 passed / 0 failed**; all eight job steps succeeded. The log contains expected malformed-JSON parser diagnostics from negative fixtures and a non-fatal actions/checkout@v4 Node.js deprecation warning during cleanup.

The participant trace recording boundary is covered by automated tests, including explicit consent, accepted event capture, allowlist rejection, cancellation semantics and evaluator-semantic exclusion. This does not verify a real user destination operation or human experience.

No runtime code changed in Session 130. The project deployment target is still absent from `project.godot`; the Trace Vault destination adapter remains gated on an explicit platform decision. Keep recording, local save, export and deletion as independent user decisions. See [Session 130 devlog](../../devlog/2026-12-24-session-130.md).


## Session 131 — 2026-12-24: repository-wide CI confirmation and platform gate

The newest repository-wide Actions run inspected is [Run #316](https://github.com/airanpaku-commits/main/actions/runs/51564966518), testing exact SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`. Job `test` (`159369159382`) completed successfully; all eight steps succeeded. The decoded 65,297-character Godot 4.4.1 log ends **487 passed / 0 failed**. Explicit assertions cover recording consent refusal, consented event capture, participant-safe object allowlist, cancelled drag semantics, separate export consent, evaluator-only fixture exclusion, explicit deletion consent and verified deletion. Expected malformed-JSON negative-fixture diagnostics do not represent failed assertions.

Current main HEAD is `a8ff6eae0b32c73813d5b0c65e1f6e325dd415fa`, a documentation-only descendant of the tested SHA. Run #316 must not be described as testing this later HEAD. No runtime or test code changed in Session 131.

The deployment target remains undeclared in `project.godot`; therefore no desktop FileDialog or browser-download destination adapter is selected. The Trace Vault destination action remains gated until the actual target is declared and platform behavior can be tested. Recording, local save, export and deletion remain independent decisions. Human comprehension, causal discovery, transfer and enjoyment remain untested. See [Session 131 devlog](../../devlog/2026-12-24-session-131.md).


## Human transfer pilot design (2026-12-24)

The pilot protocol and technical boundary are maintained in [human-transfer-pilot-protocol-v1.md](human-transfer-pilot-protocol-v1.md) and [human-transfer-pilot-technical-design.md](human-transfer-pilot-technical-design.md). The study is not ready to run: deployment target, manual readiness rehearsal, and A-to-B phase-state reconciliation remain open. No human data or results exist. Keep participant and evaluator data separate; a public hash does not make an answer key secret.


## A-to-B integrated phase contract (Session 133, 2026-12-24)

The human pilot protocol and B coordinator contract are now reconciled in [A-to-B integrated phase contract v1](a-to-b-integrated-phase-contract-v1.md). The complete session is `discovery_a -> model_commitment -> forecast_b -> transfer_b -> finished`. The B coordinator's existing `forecast_trial` maps only to `forecast_b`; `holdout_transfer` maps to `transfer_b`. It does not represent A discovery or model commitment.

Source audit found the current `HeldOutRoom` starts recording directly in `holdout_transfer`, and has no A phase, model-commitment event, B forecast gate, or coordinator guarding mutation/strike. Its current consented event capture is useful B-room infrastructure but is not an integrated transfer study. The B coordinator contract remains design-only. No runtime code or tests changed in Session 133; no CI result is claimed for the new documentation commits. See [Session 133 devlog](../../devlog/2026-12-24-session-133.md).
