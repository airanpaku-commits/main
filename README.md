# Beyond Fixed Rules

**AIによって、ゲームの可能性はどこまで広げられるのか。**

Beyond Fixed Rules は、**これまでのゲームでは実現できなかったユーザー体験を創出すること**を最終目標に、AIをゲームの根本的な仕組みに組み込み、開発者が事前に定義したルール・行動・相互作用・因果関係・展開の範囲を、プレイ中にどこまで柔軟に広げられるかを探る個人活動です。

AIの導入や既存ゲームの単なる高度化は目的ではありません。従来は成立しなかった遊び方や発見、世界との関わり方を実現し、ゲーム体験の可能性そのものを広げることを目指します。

完成したゲームを作ることだけを目的にせず、アイデア、調査、試作、失敗、考えの変化も記録し、公開していきます。

## 中心となる問い

> ゲームは、開発者が事前に定義した可能性の範囲内でしか成立しないのか？

プレイヤーの行動だけでなく、ゲームを構成するさまざまな要素を対象にします。

- ルールやゲームメカニクス
- オブジェクトの性質や用途
- 要素同士の相互作用
- 因果関係や世界の状態
- NPCの行動や自律性
- イベント、展開、攻略可能性

## 活動方針

- AIを導入すること自体を目的にしない。
- 「AIで実現できること」と「ゲームとして面白いこと」を分けて考える。
- 何を固定し、何を動的に扱うかも探求対象にする。
- 仮説の誤りや失敗も含めて記録する。
- 最初から再現性や安定性の要件を決めつけず、実験を通じて必要性を考える。
- 学術研究を装うのではなく、個人の探索・実験・開発として公開する。

## このリポジトリ

- [Experiment 001](experiments/exp-001/README.md)：未定義のオブジェクト相互作用の検証
- [Godot Prototype](prototypes/exp-001-godot/README.md)：Experiment 001の実行可能な試作
- [Technical Design](experiments/exp-001/technical-design.md)：提案プロトコルと状態管理の設計
- [Vision](vision.md)：活動の目的と探求範囲
- [用語辞書（Glossary）](docs/glossary.md)：研究・設計・実装・評価で使う標準用語
- [Research](research/README.md)：関連研究・技術の調査
- [Devlog](devlog/2026-12-18.md)：活動開始時点の記録
- [Experiment template](templates/experiment.md)：実験記録用テンプレート
- [Idea template](templates/idea.md)：アイデア・仮説の記録用テンプレート

## 記録方針

調査・検討・実装・検証の内容と結果は必ずリポジトリに記録します。成功だけでなく、失敗、否定的な結果、仮説の棄却、未確認事項、判断理由も残し、後から経緯と再現手順を追える状態にします。実行していないテストを成功として記録せず、検証結果は実際のログなどで確認できた範囲に限定します。

## 最新の検証状況

- [GitHub Actions Run #11](https://github.com/airanpaku-commits/main/actions/runs/50337809089)：Godot 4.4.1、54 passed / 0 failed（jobログで確認）。
- 動的プロパティ登録と提案適用のテストは成功。
- AIによる未知相互作用生成と、人間によるゲーム体験評価は未実施。

## 進め方

1. 関連研究・技術・既存ゲームを調べる。
2. 面白そうな仕組みや仮説を記録する。
3. 小さなプロトタイプを作り、実際に試す。
4. 結果と考えの変化を公開し、他の人と議論する。

## 参加・交流

IssueやDiscussionsを通じた意見・アイデア・関連事例の共有を歓迎します。まだ方向性が固まっていない部分も含め、活動の過程をオープンにしていきます。


## 最新の検証状況（2026-12-19）
- [GitHub Actions Run #14](https://github.com/airanpaku-commits/main/actions/runs/50371971706)：Godot 4.4.1、74 passed / 0 failed。jobログでProject Import、Main Scene Smoke Test、Domain Testsの集計を確認。
- 多段階因果連鎖のテストを追加。これは手作り提案による状態遷移・履歴・前提条件の対照テストであり、未知の相互作用生成や新しいユーザー体験の実証ではない。
- AIによる一般化された未知相互作用生成と人間による面白さ評価は未実施。


## 次の実験
- [Experiment 002 — Causal Discovery Under Intervention](experiments/exp-001/causal-discovery-protocol.md)：固定レシピにない相互作用を、介入・対照・反事実・hold-outで検証する計画。プロトコル策定段階であり、実験結果ではない。

## 最新CI（2026-12-19）
- [Run #14](https://github.com/airanpaku-commits/main/actions/runs/50371971706)：最新のActions run。job testはcompleted/success。実ログでGodot 4.4.1、Project Import、Main Scene Smoke Test、Domain Testsの **74 passed / 0 failed** を確認。
- 今回の最新調査・文書設計コミットはRun #14より後のため、そのコミット自体に対するCIは未実行。コード変更は行っていない。
- AIによる未知相互作用生成、hold-out一般化、人間による体験評価は未実施。

## Experiment 002の実装ゲート
- Treatment / Control / Negative Controlの評価方針を策定済み。
- WorldStateの初期化・clone契約とresolverへのhold-out答え漏洩防止を、ハーネス実装前にテストする必要がある。
- 汎用操作プリミティブは事前知識として公開し、特定ペアを符号化したものは固定レシピとして扱う。


## 2026-12-19 — Matched-trial infrastructure progress
- Added `WorldState.deep_clone()` to preserve objects, dynamic schema, revision, and history while ensuring nested data independence.
- Added tests for baseline equivalence and source/sibling isolation.
- This is infrastructure only. Treatment/control runner, resolver information boundary, hold-out freeze, and player-value evaluation remain incomplete.


## CI更新（2026-12-19 07:24 JST）
- [Run #16](https://github.com/airanpaku-commits/main/actions/runs/50401106721)：deep-clone実装とテストを含むcommit `9cf643e` に対して実行中。CheckoutとGodot installは成功、Project Importは実行中、Smoke TestとDomain Testsは未実行。したがって新規cloneテストの結果・件数は未確認。
- 直近の完了runは#14（job success）。今回の取得ではRun #14のjob/step完了状態を確認したが、ログ本文は取得できず、74件の集計行を独立に再確認できていない。以前の記録にある74件は過去セッションの確認記録として保持し、今回の再検証結果とは区別する。


## 最新CI（2026-12-19 08:23 JST）
- [Run #16](https://github.com/airanpaku-commits/main/actions/runs/50401106721)：deep-cloneテストは **84 passed / 1 failed**。Project ImportとMain Scene Smoke Testは成功。Domain Testsでnested history mutationがsourceへ漏れる問題を検出。
- 修正コミット `884165e` でDictionary/Arrayの再帰的コピーを明示し、`896afe3` でsourceとsibling双方のnested history独立性テストを強化。
- [Run #17](https://github.com/airanpaku-commits/main/actions/runs/50409904573) と [Run #18](https://github.com/airanpaku-commits/main/actions/runs/50409906697) は確認時点でqueued。修正後のテスト結果・件数は未確認。
- [Run #15](https://github.com/airanpaku-commits/main/actions/runs/50401102555) はsuccessだが、修正後のテストを含まない。Run #16の失敗を成功で置き換えない。
- 今回の修正は実験環境の独立性に関するもの。因果発見・未知相互作用の一般化・プレイヤー価値は未実証。


## CI update — 2026-12-19 08:23 JST (correction)
- Run #16: 84 passed / 1 failed.
- Run #17: 84 passed / 1 failed.
- Run #18: 84 passed / 2 failed.
- Re-analysis found the failures were test-fixture indexing errors: history[0] is the schema-registration entry (value 1), while history[1] is the seeded proposal entry (value 2). The test had changed index 0 to 99 while expecting it to remain 2. The previous diagnosis blaming nested duplicate semantics was incorrect and is explicitly corrected in the experiment notes/devlog.
- Commit `5bf8826` changes the mutation/assertion to history[1]. [Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311) was queued at the latest check. No post-fix test result is claimed.


## Run #19 verified result (2026-12-19)

[GitHub Actions Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311), commit `5bf8826`, completed successfully. The job step summaries show Project Import, Main Scene Smoke Test, and Domain Tests succeeded. The decoded job log confirms **TEST SUMMARY: 86 passed, 0 failed**. The corrected nested-history isolation assertions passed, including source and sibling isolation. Runs #16–#18 remain recorded as failed; the history is not overwritten. This validates the corrected clone regression test on this commit, not the causal discovery runner or player-value claims.


## 2026-12-19 — Matched-trial runner added
- Added `MatchedTrialRunner` to clone one frozen baseline into treatment, control, and negative-control worlds and capture each arm's initial snapshot, schema, revision, history, and intervention outcome.
- Added domain tests for identical starting conditions, independent world instances, treatment-only candidate-property change, unrelated negative-control change, and frozen-baseline isolation.
- This runner executes supplied Callables; it does not discover causes, decide which interventions are valid, or receive/withhold a hidden answer key on behalf of an AI resolver. No resolver is called from this API.
- CI for the new commits is pending verification. Do not infer test success from earlier Run #19.


## Matched-trial runner CI result (2026-12-19)

[GitHub Actions Run #21](https://github.com/airanpaku-commits/main/actions/runs/50418001426), commit `f98739e27356f23b09c5897550c70221ceca10b9`, completed successfully. Job `test` and its Project Import, Main Scene Smoke Test, and Domain Tests steps all completed successfully. The decoded job log confirms Godot 4.4.1 and **TEST SUMMARY: 97 passed, 0 failed**. New matched-trial assertions for the three callable arms, equal initial schema, frozen-baseline isolation, and independent world instances appear as PASS lines. Run #20 for the runner-only commit was still in progress at the latest query; Run #21 covers the runner plus test changes. This is a code/test result only; later documentation commits were not independently tested. No failures occurred in Run #21, so no fix/retry was needed.


## 2026-12-19 — Resolver-facing blind trial API

Added `MatchedTrialRunner.run_blind()` and a deterministic test resolver. The resolver receives a trial snapshot and public context, not the arm label or an answer-key parameter. The returned proposal is passed through the normal WorldState validator. This is intended to make accidental leakage less likely and the call contract auditable.

Important limitation: GDScript Callables can capture external state. This API is not a sandbox and does not guarantee isolation from malicious or careless resolver code. New commits `0f1c423` and `20147de` have been pushed; CI has not yet been verified. Previous verified Run #21 remains 97 passed / 0 failed, but predates these changes.


## Latest verified CI and resolver-context correction — 2026-12-19

- [Run #23](https://github.com/airanpaku-commits/main/actions/runs/50425031770), commit `20147de`, completed successfully. The `test` job, Project Import, Main Scene Smoke Test, and Domain Tests all completed successfully. Decoded job log confirms Godot 4.4.1 and **107 passed, 0 failed**. This includes the prior blind-trial interface tests, but not the later allowlist patch below.
- Code review found a gap in the prior claim that evaluator fields were excluded: `run_blind()` forwarded caller-provided contexts unchanged, and the test only supplied contexts without evaluator fields. That test demonstrated absence in its fixture, not enforcement by the runner.
- Added an explicit public-context allowlist (`observations`, `available_primitives`, optional integer `budget`) and a regression test that rejects an `answer_key` field. This is accidental-leakage prevention, not a security sandbox; semantic leakage inside observations and Callable closures remain possible.
- [Run #24](https://github.com/airanpaku-commits/main/actions/runs/50431365288) covers the allowlist code and test commit. At the time of this record it was in progress; no result or test count is claimed yet.
- No causal discovery, hold-out generalization, or player-experience benefit has been demonstrated.


## Blind-context allowlist CI outcome — 2026-12-19
- [Run #24](https://github.com/airanpaku-commits/main/actions/runs/50431365288), commit `1d79b6d`, failed in Domain Tests: **98 passed / 1 failed**. Project Import and Main Scene Smoke Test succeeded. The code had begun requiring the new public-context envelope, while the test fixture still used the old direct target/property/value shape.
- Updated the resolver fixture to use `observations` and `available_primitives`, and added a negative test that supplies `answer_key` and expects rejection.
- [Run #25](https://github.com/airanpaku-commits/main/actions/runs/50431380111), commit `1d03132`, completed successfully. All workflow steps succeeded and the decoded job log confirms **108 passed / 0 failed**.
- The allowlist enforces top-level shape only. It does not prove semantic blindness or sandbox arbitrary Callable code.


## CI・研究状況の更新（2026-12-19 12:24 JST）
- [GitHub Actions Run #25](https://github.com/airanpaku-commits/main/actions/runs/50431380111)：commit `1d0313283069ead9771eb8fe3a2025f59ed65215`、Godot 4.4.1。job `test` と Checkout / Install Godot / Project Import / Main Scene Smoke Test / Domain Tests がすべてsuccess。jobログ末尾で **108 passed, 0 failed** を確認。
- Run #24 は98 passed / 1 failed。allowlist形式へのテストfixture移行漏れが原因で、Run #25は修正後のテストを含む。
- [Discovery Benchmark v1](experiments/exp-001/discovery-benchmark-v1.md)を追加。公開リポジトリ内のanswer keyは秘匿できず、ハッシュは完全性の証明であって秘密保持ではないことを明記。公開ケースはtransparent regressionとし、private generalizationは別の評価境界ができるまで主張しない。
- DiG-bench（70 discovery games、21 public / remainder private）とLab-Games（6 CPU-only environments、task successとmechanism understandingの分離）を調査記録に追加。
- 今回は仕様・研究記録のみ更新。新しいGodotコード、benchmark case、property-only baselineは未実装・未実行。AI API・外部費用なし。


## Player-discovery micro-scenario (2026-12-19)
- Added [Micro-scenario 001 — The Listening Span](experiments/exp-001/micro-scenario-001-listening-span.md), a design-only hypothesis for discovering vibration transmission through qualitative feedback and transferring that discovery to open a route.
- This is not implemented or playtested. No Godot scene or simulation was added in this session.
- Latest verified CI remains [Run #25](https://github.com/airanpaku-commits/main/actions/runs/50431380111): Godot 4.4.1, all workflow steps successful, **108 passed / 0 failed** in the decoded job log. Run #25 predates the new scenario/devlog documents and does not test them.
- Next: implement a minimal deterministic vibration model and replayable player action/observation log; test transfer and misleading-cue variants before human playtesting.


## Player-authored affordance evaluation
- [Player-authored affordance test v1](experiments/exp-001/player-authored-affordance-test-v1.md)：The Listening Spanを単なる物理パズルと区別するため、明示目標あり/なしの比較実験を定義。未実装・未プレイテスト。
- [Session 14 devlog](devlog/2026-12-19-session-14.md)：今回の調査、判断、未検証事項、次の実装ゲート。


## Research update — Session 15 (2026-12-19)
- Added [CausalGame implications](research/causalgames-implications.md): ICML 2026 benchmark abstract reports 29 frontier LLM agents struggled to reliably recover causal relationships across 14 interactive settings. This is an author-reported result; no reproduction was performed.
- Decision: defer an LLM resolver. First implement a deterministic vibration model with replayable traces and falsifiable positive, negative, misleading-cue and transfer tests.
- [Session 15 devlog](devlog/2026-12-19-session-15.md) records repository inspection, alternatives, CI evidence, comment-watch scope and unresolved questions.
- Latest verified code CI remains [Run #25](https://github.com/airanpaku-commits/main/actions/runs/50431380111): Godot 4.4.1, **108 passed / 0 failed** in decoded job logs. This run targets commit `1d03132`, not the later documentation commits. No tests were run in Session 15.
- Run #24 remains recorded as failed (98 passed / 1 failed); the failing assertion was `blind runner executes three public-context arms`. Run #25 is the later successful run.



## Prototype update — deterministic vibration substrate (2026-12-19)
- Added a small graph-based vibration propagation model with mass, stiffness, damping, directed connections and a frequency-response approximation. It is an inspectable toy model, not a physically complete wave solver.
- Added tests for multi-hop transmission, disconnected nodes, attenuation, damping, frequency mismatch, natural frequency and invalid inputs.
- [Run #34](https://github.com/airanpaku-commits/main/actions/runs/50465370299) is the latest verified CI for the current prototype code: Godot 4.4.1, Project Import / Main Scene Smoke Test / Domain Tests succeeded, and the decoded log confirms **120 passed / 0 failed**.
- The CI test step now explicitly fails on Godot script-load/runtime error markers after earlier parse errors produced misleading old test summaries. See [Session 16](devlog/2026-12-19-session-16.md) and [technical design](experiments/exp-001/technical-design.md) for the full failure/correction history.
- The vibration model is not yet connected to the playable scene or player input. No player discovery, transfer, novel affordance, or fun claim is made.


## Replayable vibration action adapter (2026-12-19)
- Added `VibrationExperiment.perform_strike()` to map one strike input to the deterministic vibration model and return an ordered action/observation trace.
- The observation layer reports qualitative detection/intensity categories separately from the model's numerical result. It is an experiment adapter, not yet connected to the player-facing scene.
- Added regression assertions for trace ordering, second-hop observation, disconnected-node exclusion, deterministic replay, and invalid-input rejection. CI result is pending/recorded in Session 17 after log inspection.


## 2026-12-19 — Replayable vibration trace and player empowerment criteria
- Added `VibrationExperiment.perform_strike()` to create deterministic action→observation traces. It is not yet connected to the playable scene.
- [Run #36](https://github.com/airanpaku-commits/main/actions/runs/50470475930): Godot 4.4.1; all workflow steps succeeded; decoded job log confirms **130 passed / 0 failed** for code commit `5d9bf40`.
- Added research on player empowerment and agency measurement. A new combination is not sufficient; the candidate use must create a persistent capability that enables further player-selected actions or goals.
- Human discovery, transfer, player-authored use and fun remain untested. See [Session 17](devlog/2026-12-19-session-17.md).


## 2026-12-19 — Player-controlled vibration input

- Connected the deterministic strike adapter to the main scene. Players can strike the metal source and vary the input frequency; qualitative responses are shown for connected and disconnected nodes.
- Session traces are currently held in memory only. The graph, connections, strike amplitude and observation threshold are authored; no human playtest or player-authored use is established.
- [Run #38](https://github.com/airanpaku-commits/main/actions/runs/50475944704): Project Import, Main Scene Smoke Test and Domain Tests succeeded; decoded log confirms **130 passed / 0 failed** for code commit `d009c0e`.
- See [Session 18](devlog/2026-12-19-session-18.md) and [prototype README](prototypes/exp-001-godot/README.md).


## 現在の検証状況（2026-12-19 22:23 JST）

- 最新のActions runとして確認できたものは [Run #41](https://github.com/airanpaku-commits/main/actions/runs/50481688813)。コードコミット `b84072c661ef9eb76bbf6ddede446da06a7b67bb` を対象とし、job `test` と全stepがcompleted/success。実際のjobログでGodot 4.4.1、**134 passed / 0 failed** を確認。
- Run #41より後の文書コミット（用語辞書、Session 21研究ノート、Session 22プレイヤー目標プロトコルを含む）は、確認時点で後続Actions runがなく、CI未確認。コード変更は行っていない。
- [Player-authored goal protocol](experiments/exp-001/player-authored-goal-protocol.md) は設計案のみ。現在のプロトタイプはプレイヤー目標入力、自由なトポロジー構築、参加者トレース永続化、評価者専用結果保管を備えておらず、同プロトコルを実行できない。
- 人間によるプレイテスト、因果理解、未知配置への転移、プレイヤー価値は未確認。


## Capability audit update (2026-12-19)

- [Current capability audit](experiments/exp-001/current-capability-audit.md): the existing single cable-to-weight toggle supports only one authored route and its inverse. It cannot express materially different multi-target or reusable routing goals. Free-text goal capture alone would not close this gap.
- The latest commit on main at this inspection is `9927d38aaba2a1b94ed7ec34582eba52bacc7540`. The latest Actions run available through the connected Actions lookup remains [Run #41](https://github.com/airanpaku-commits/main/actions/runs/50481688813), targeting code commit `b84072c`. Its job log confirms **134 passed / 0 failed**. No run was returned for the current documentation-only HEAD; do not treat Run #41 as verification of later commits.


## Next design gate (2026-12-20)

- [Generic topology operation specification](experiments/exp-001/generic-topology-operation-spec.md) defines the smallest proposed connect/disconnect vocabulary and a scripted two-goal capability fixture. It is design-only; current gameplay code and CI test counts are unchanged.

## Generic topology prototype status (2026-12-20)

- Added an isolated directed `TopologyGraph` runtime component with generic connect/disconnect validation and stable edge identities.
- Added scripted two-goal capability tests using the existing vibration model, including negative-control and prerequisite-removal cases.
- The component is not yet integrated into the player-facing scene. Scripted expressivity is not evidence of player-authored discovery, transfer, or fun.
- [GitHub Actions Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814)：topology graph and capability tests、Godot 4.4.1、**160 passed / 0 failed**（jobログで確認）。後続の文書のみのコミットは対象外。


## Diegetic topology interaction — design gate (2026-12-20)
- [Diegetic topology interaction](experiments/exp-001/diegetic-topology-interaction.md)：プレイヤーがケーブル端を物体の接触面へ取り付ける操作を、汎用TopologyGraphへ接続する設計案。グラフエディタや対象別ボタンは採用しない。
- 研究上の根拠として、Minecraftでの人間による目標生成（familiarity / concreteness / complexity）と、初見ゲームに対する人間の推論研究を追加確認。
- 今回は文書・設計のみ更新。空間シーン、接続操作UI、interaction controller、プレイテストは未実装。
- [Session 26](devlog/2026-12-20-session-26.md) に検討、代替案、CI確認、制約、次の作業を記録。
- [Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814) はコード/test commit `251730e` に対してsuccess、実ログでGodot 4.4.1、160 passed / 0 failedを確認。現在の文書HEADに対するCIは未確認。


## CI correction status — 2026-12-20
- Run #56 failed: 137 passed / 7 failed. Job logs identified explicit bool typing required for Dictionary.has() expressions; other missing-method failures were cascading parse/load errors. A new capacity test also incorrectly rejected a valid second incident connection.
- Fixed in `9fd703e` and `cb3dfd1`. Run #59 for the test-fix commit was queued at the latest check. Do not claim the correction passes until logs confirm it.


## 物理トポロジーの相反性テスト修正（2026-12-20）
- Run #61（commit `cdf92d4`）は **166 passed / 2 failed**。実ログの診断では、伝播グラフにA-BとA-Cの2辺が残っていた一方、物理ノード定義はA/Bのみで、両方向の伝播結果が `edge references an unknown node` により無効化されていた。逆方向探索の欠陥とは確認されていない。
- テスト fixture から容量確認用A-C辺を除去し、診断出力を削除した（`d6d9417`, `7edde9f`）。Run #61の失敗は履歴として保持する。
- 修正後CIは未確認。次は新しいActions runのjobログを確認し、成功するまで空間操作の実装へ進まない。
- 詳細：[Session 28](devlog/2026-12-20-session-28.md)。



## Runtime reciprocal-topology integration — 2026-12-20
- The Listening Span main scene now creates and toggles its passive cable edges through `TopologyGraph`; the runtime vibration model receives undirected physical edges. Scene integration tests exercise the instantiated scene, disconnect/reconnect behavior, edge identity and preserved 0.8 coupling.
- [Run #69](https://github.com/airanpaku-commits/main/actions/runs/50541597557), commit `5a3e3ad`: Godot 4.4.1, **174 passed / 0 failed**, confirmed in decoded job logs. [Run #70](https://github.com/airanpaku-commits/main/actions/runs/50541620411) targets later documentation and was still in progress at the latest check; no result is claimed for it.
- This is integration correctness, not evidence of novel player experience. Spatial endpoint selection, player-created connections and human evaluation remain unimplemented.
- Details: [Session 29](devlog/2026-12-20-session-29.md).


## Runtime coupling regression — 2026-12-20

A source audit found that the initial scene connections explicitly used coupling 0.8, but reconnect and reset called `connect_nodes()` without the optional coupling argument, silently falling back to 1.0. The prior 174-test suite asserted initial values but not transition values. The runtime now uses one named `WEIGHT_CABLE_COUPLING = 0.8` constant for initial construction, reconnect, and reset. Scene tests assert 0.8 after reconnect and baseline reset. Commits: `12c4bdf`, `5a74a52`. Runs #72 and #73 were in progress at the latest check; no result is claimed. See [Session 30](devlog/2026-12-20-session-30.md).


## CI correction note — 2026-12-20
Runs #72 and #73 failed with **167 passed / 2 failed**. The decoded logs show a GDScript parse error caused by a missing opening brace in the `NODE_LABELS` dictionary after the coupling-constant edit; two main-scene assertions failed as a consequence. Corrected in `d86e400`. Run #75 had passed import and smoke test, with Domain Tests still running at the latest check. No final count is claimed.


## Coupling transition fix — verified (2026-12-20)
- The live scene now uses one named 0.8 coupling constant for initial construction, reconnect and reset. Scene integration assertions verify coupling after reconnect and baseline restoration.
- Runs #72, #73 and #74 failed with 167 passed / 2 failed because the edit accidentally removed the opening brace from the `NODE_LABELS` dictionary. The decoded logs showed a GDScript parse error and two downstream scene assertions failing.
- Corrected in `d86e400`. [Run #75](https://github.com/airanpaku-commits/main/actions/runs/50548093795) completed successfully; all workflow steps succeeded and the decoded log confirms **176 passed / 0 failed** on Godot 4.4.1.
- The later documentation commit has Run #76 queued; it is not needed to validate the code fix, and no result is claimed for it yet. Details: [Session 30](devlog/2026-12-20-session-30.md).


## Latest CI (2026-12-20)
- [Run #76](https://github.com/airanpaku-commits/main/actions/runs/50548167864), commit `1324fd4`: completed success; Godot 4.4.1, **176 passed / 0 failed**, verified from decoded job logs and all workflow steps.
- [Run #77](https://github.com/airanpaku-commits/main/actions/runs/50548244899), commit `dfd62a4`: latest repository-wide run at this check; queued. Do not infer its result.
- The code correction itself is covered by [Run #75](https://github.com/airanpaku-commits/main/actions/runs/50548093795), commit `d86e400`, also **176 passed / 0 failed**.


## Latest verified CI — 2026-12-20
- [Run #77](https://github.com/airanpaku-commits/main/actions/runs/50548244899), commit `dfd62a4`: success; Godot 4.4.1; **176 passed / 0 failed** from decoded job log; all workflow steps succeeded.
- Current HEAD `a532dce` adds only devlog, technical-design and root README records after #77. No runtime code or prototype files changed after the verified run.


## Spatial interaction design audit — 2026-12-20
- Session 31 found that the generic graph connects whole nodes, while the planned diegetic interaction selects individual cable ends and contact ports. A controller-side occupancy map would duplicate graph rules and conceal this mismatch.
- Decision: specify explicit port identities and component-internal cable transmission before implementing drag/drop. No runtime code or tests changed in this audit.
- Run #77 is verified at Godot 4.4.1, 176 passed / 0 failed, from its decoded job log; it targets dfd62a4, not current HEAD. Commit-scoped lookup for current HEAD returned no run; repository-wide latest-run enumeration is unavailable through the connected GitHub interface.

## Port-level topology design gate (2026-12-20)

Experiment 001 now has a [port-level topology contract](experiments/exp-001/port-level-topology-contract.md). It separates component-owned ports and internal transfer from player-created external attachments, with per-port capacity and exact connection identity. This is design only; runtime implementation and spatial interaction remain pending. See [Session 32](devlog/2026-12-20-session-32.md). Run #77 is verified at 176 passed / 0 failed on Godot 4.4.1 for commit dfd62a4, not the current documentation HEAD.


## Port topology implementation spike (2026-12-20)

Session 33 adds an isolated component/port topology model and regression assertions for port identity, per-port capacity, exact detach and persistence of component-internal transfer. It is not yet wired into the Listening Span scene, and its topology projection is not yet a physics-ready vibration-model input. The new tests await a CI run that includes the test-runner commit; no new pass count is claimed. See [Session 33](devlog/2026-12-20-session-33.md).


### CI failure diagnosis and correction — Session 33 (2026-12-20)
- Run #82 (ID 50565449515) failed: **193 passed / 2 failed**. Decoded log showed the projection-key assertion still expected delimiter-based IDs after the implementation changed to JSON-encoded component/port pairs; the detach test also expected 2 projected edges although the fixture correctly retained one internal link plus two external attachments after removing only the source attachment (3 edges total).
- Run #83 (ID 50565455303) included the collision-safe vertex-key expectation and failed **194 passed / 1 failed**. Its only remaining failure was the incorrect edge-count expectation.
- Corrected the assertion to 3 in commit `14d06a7`. Run #85 (ID 50565522797) was queued and then observed in progress at Verify project import; no result or count is claimed yet.
- The failures were test-expectation errors, not evidence that the graph operation itself failed. The corrected run must confirm this; inspect its job and decoded log before treating the spike as validated.


### Port topology CI correction — verified (2026-12-20)
- Run #85 (ID 50565522797), associated with test correction commit `14d06a7`, completed successfully. Job `test` and all steps (Checkout, Install Godot, Verify project import, Smoke test main scene, Run domain tests, cleanup) completed successfully.
- Decoded job log confirms Godot 4.4.1 and **195 passed / 0 failed**. The log contains the port-level regression suite and the corrected edge-count assertion. [Run #85](https://github.com/airanpaku-commits/main/actions/runs/50565522797).
- This verifies the port graph and tests as of `14d06a7`. Subsequent documentation-only commits are not covered by Run #85. No claim is made that the current documentation HEAD has a separate CI run.


## Port topology adapter progress (2026-12-20)

Added an explicit port-to-vibration adapter spike. It joins the already-tested component/port topology representation to the existing signal model without conflating topology and physical parameters. Tests cover a complete cable path, reciprocal propagation, coupling preservation and detach counterfactuals. Test commit 464cd6b is awaiting direct CI-log verification; the earlier Run #87 (195 passed / 0 failed) predates this adapter and does not cover it. The work remains infrastructure, not proof of a novel player experience.

## CI verification — 2026-12-20

- [GitHub Actions Run #89](https://github.com/airanpaku-commits/main/actions/runs/50570102154), for test commit 464cd6b9c5f9fba7f8bc2738973b61df67162983, completed successfully.
- Job test and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all completed successfully.
- Decoded job log confirms Godot 4.4.1 and **210 passed / 0 failed**. This includes the adapter integration/counterfactual tests.
- Run #90 for a later prototype README documentation commit was queued at the time of inspection; it is not needed to validate the adapter code and must not be described as complete.

## Non-finite physics input guard — Session 35

A source audit found that NaN/infinity could bypass ordinary range checks in the port adapter and vibration model. Added finite-value validation for physical node values, coupling and strike inputs, with regression tests. CI is pending; previous verified baseline remains Run #89 at 210 passed / 0 failed on commit 464cd6b, not this change. See devlog/2026-12-20-session-35.md.

Session 35 finite-input correction verified by [Run #94](https://github.com/airanpaku-commits/main/actions/runs/50575566815): Godot 4.4.1, **216 passed / 0 failed**, including NaN/infinity regressions. This covers code/test commit a5a48dd, not subsequent documentation commits. The current vibration equation remains a heuristic, not a calibrated SDOF response.

## Parameter identifiability finding — 2026-12-20

The current vibration model has structural parameter ambiguities: mass/stiffness ratios and coupling/damping combinations can be observationally equivalent, while the struck source node's parameters do not affect first-hop response. The player-facing objective should be predicting observable intervention outcomes, not identifying hidden parameter values. See [Vibration parameter identifiability audit](experiments/exp-001/vibration-parameter-identifiability-audit.md) and [Session 36 devlog](devlog/2026-12-20-session-36.md). Regression tests were added in `ed9a2c8`; CI is pending verification.



## Parameter identifiability — CI verified (2026-12-20)
- [Run #97](https://github.com/airanpaku-commits/main/actions/runs/50581421603), test commit `ed9a2c8`: Godot 4.4.1, all workflow steps successful, decoded job log confirms **220 passed / 0 failed**. Includes the mass/stiffness equivalence, coupling/damping equivalence and source-parameter invariance assertions.
- Current repository HEAD is later documentation commit `26cb852`; Run #97 verifies the test commit, not the current documentation HEAD.
- Next gate: implement a player-observable prediction trial (matched interventions, pre-outcome forecasts/confidence, scoring, negative control and hold-out topology) before adding AI or model complexity. No human experience claim is made.


## Session 40 — local trace storage design (2026-12-20)

The in-memory session recorder is verified, but persistence is not implemented. The next engineering gate is consent-first, local-only storage with explicit save/export/delete and evaluator-data separation. See [Session Trace Storage Contract](experiments/exp-001/session-trace-storage-contract.md) and [Session 40 Devlog](devlog/2026-12-20-session-40.md). This is infrastructure for trustworthy research, not evidence of a novel player experience.


## Session 41 — consent-first trace persistence

The in-memory session recorder now has a separate opt-in local save/load adapter with staged validation and replacement recovery. Run #110 (https://github.com/airanpaku-commits/main/actions/runs/50618887485) verifies the implementation and failure-injection tests: Godot 4.4.1, **246 passed / 0 failed**. Export/delete, scene integration, cross-platform crash behavior and human experience evaluation remain unresolved. See Session 41 Devlog (devlog/2026-12-20-session-41.md) and storage contract (experiments/exp-001/session-trace-storage-contract.md).


## Session 42 — trace lifecycle gate (2026-12-20)

Session 41 adds consent-gated local save/load; it does **not** yet gate in-memory recording on recording consent. Run #111 confirms the current storage baseline at Godot 4.4.1, **246 passed / 0 failed** (decoded job log): https://github.com/airanpaku-commits/main/actions/runs/50619015595. Export, verified deletion, end-to-end recording consent, platform export UI and human validation remain open. Next: implement lifecycle gating and explicit export/delete with failure-injection tests. Details: [Session 42](devlog/2026-12-20-session-42.md).


## Session 43 — recording-consent gate prototype (2026-12-20)

- Added `SessionRecordingSession`: it creates a recorder only after explicit recording consent, routes event capture through the active session, and closes the capture gate on finish.
- Added regression assertions for declined consent, no active recorder, rejected pre-consent capture, consented start, accepted capture, finish, retained participant trace, and rejected post-finish capture.
- This is a lifecycle boundary, not a security sandbox: code holding the returned completed recorder can still mutate it, and no revocation/retention UI is implemented. Persistence consent remains separate.
- The new test commit has no Actions run returned by commit-scoped lookup at the time of this record. No test count or pass is claimed. Previous verified baseline is Run #111 (246 passed / 0 failed), which predates this code.
- Export, verified deletion, platform destination UI, target-device filesystem behavior, and human consent-comprehension testing remain open.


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


## Session 46 — Trace Vault consent contract (2026-12-21)

Added a platform-neutral contract for a separate Trace Vault surface. It keeps recording, local persistence, export and deletion as independent choices; forbids implied upload/secure-erasure claims; and requires honest failure states. No runtime UI or participant validation is claimed. See [contract](experiments/exp-001/trace-vault-ui-contract.md) and [Session 46 devlog](devlog/2026-12-21-session-46.md).


## Session 48 — Trace discovery implementation (2026-12-21)

Implemented validated local trace discovery for Trace Vault. The filesystem adapter performs bounded direct-child enumeration (500 entries maximum) and file-size inspection; the store validates candidate JSON through the recorder schema and returns deterministic metadata-only summaries. Invalid, oversized and unreadable candidates are diagnosed instead of presented as valid traces. The per-file limit is 1 MiB, but the aggregate scan budget and UI remain open. CI for this implementation is pending verification; the previous Run #117 (263 passed / 0 failed) predates these changes. This is research infrastructure, not proof of a novel player experience. See [Session 48 devlog](devlog/2026-12-21-session-48.md).


### Session 48 CI correction and result (2026-12-21)
- Runs #121–#124 failed because a new GDScript test local could not infer its type from a Variant conditional expression. The failure was in test script parsing; Project Import and Main Scene Smoke Test succeeded, but Domain Tests did not run.
- Corrected by explicitly typing the summary variable as Dictionary.
- [Run #125](https://github.com/airanpaku-commits/main/actions/runs/50669649638), commit c96b7a5, completed successfully. Decoded job log confirms Godot 4.4.1 and 274 passed / 0 failed; all workflow steps succeeded.
- This validates the trace discovery code/test commit, not a Trace Vault UI or novel player experience.


## Session 49 — Aggregate trace discovery budget (2026-12-21)

Added a 16 MiB aggregate candidate-byte ceiling to validated trace discovery, with an all-or-nothing overflow error and regression coverage. This narrows research-data resource usage; it does not advance the novel player-experience claim by itself. CI is pending verification in Runs #127/#128. See [Session 49 devlog](devlog/2026-12-21-session-49.md).


## CI checkpoint — 2026-12-21 Session 50
- [Run #128](https://github.com/airanpaku-commits/main/actions/runs/50675568567), test commit `1ad885f`, remains in progress. Checkout, Install Godot, Project Import, and Main Scene Smoke Test succeeded; Domain Tests are still running. The live log did not yet contain a test summary, so no pass count or success is claimed.
- [Run #127](https://github.com/airanpaku-commits/main/actions/runs/50675560023) verifies the aggregate-budget code before its regression test: Godot 4.4.1, 274 passed / 0 failed. It does not cover the new aggregate-overflow test.
- Session 50 added only a dated verification record; no runtime code changed. Trace Vault remains research infrastructure. Next priority after CI verification is a player-observable prediction and hold-out transfer trial, not more instrumentation.
- Details: [Session 50 devlog](devlog/2026-12-21-session-50.md).


## Session 51 — CI remains blocked; prediction/transfer trial specified
Run #128 for the aggregate trace-budget regression test remains in progress. Its job log endpoint returned unreadable repeated characters and no test summary; no pass/fail count is claimed. Run #127's 274/0 result predates that regression test. No runtime code changed. Trace Vault expansion is paused; the next research step is a no-AI, pre-outcome player prediction task followed by a structurally different hold-out topology. See [Session 51 devlog](devlog/2026-12-21-session-51.md).

### Session 54 — Trace discovery budget preflight

Trace discovery now checks the complete eligible candidate-size total before reading any files, rejecting aggregate overflow without parsing candidates. Added a zero-read regression assertion and replaced the oversized malformed test fixture with valid JSON to keep CI diagnostics bounded. Commits 98df3da and 89bde2c; CI pending. This improves research-data resource handling, not the player experience directly. See [Session 54 devlog](devlog/2026-12-21-session-54.md).


### Session 54 CI verification

[Run #133](https://github.com/airanpaku-commits/main/actions/runs/50714255450) completed successfully for test commit 89bde2c. All workflow steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**, including the assertion that aggregate overflow is rejected before candidate reads. [Run #132](https://github.com/airanpaku-commits/main/actions/runs/50714252228) verifies the preflight code at **282 passed / 0 failed** before the zero-read assertion. Runs #130/#131 remained in progress with no terminal summary; no result is inferred. See [Session 54 devlog](devlog/2026-12-21-session-54.md).


## Verification follow-up — 2026-12-21

Run #134 (prototype README commit 8fb2ffdc2dd26bc818d6b95057f28c1145499c82) subsequently completed successfully. Job test and all workflow steps succeeded; decoded job log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #134](https://github.com/airanpaku-commits/main/actions/runs/50714304868). Run #135, triggered by the CI-recording update in the prototype README (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06), is now the latest run and was still in progress at the time of this follow-up; its Install Godot step was in progress, so no result is claimed. The successful Run #133 remains the code/test evidence for the zero-read assertion.


## Verification follow-up 2 — 2026-12-21

Run #135 (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06) completed successfully after the previous note. Job test and all steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. The log contains one expected JSON parser diagnostic from the small malformed-record fixture; the test job still completed successfully and the summary is explicit. [Run #135](https://github.com/airanpaku-commits/main/actions/runs/50714403442). The latest repository-wide run is now #136 for commit 4f7ace82cb615b8747a045590a234c65874e9c56, currently queued; no result is claimed for #136. The directly relevant code/test evidence remains Run #133 (283/0, including zero-read assertion).


## Verification follow-up 3 — 2026-12-21

Run #136 (commit 4f7ace82cb615b8747a045590a234c65874e9c56) completed successfully. Job test and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #136](https://github.com/airanpaku-commits/main/actions/runs/50714454815). Run #137 for commit 9c3f6bb08ab3aea1164e5d263428772d26886ff0 is the latest run and was queued at the time of this note; no result is claimed. Runs #133–#136 each verify the code/test tree with 283 passed / 0 failed; Run #133 is the direct evidence for the new zero-read assertion.


## Session 55 — Typed forecasts without invented probabilities (2026-12-21)

The event recorder now writes schema v2 forecasts with an explicit kind. Probability forecasts remain numeric; categorical forecasts store none/weak/medium/strong and optional self-reported ordinal confidence (1–5). Schema-v1 traces remain loadable and migrate probability records into the explicit v2 form. This is measurement integrity, not evidence of player understanding or calibrated confidence. See [Session 55 devlog](devlog/2026-12-21-session-55.md).


### Session 55 CI verification

Run #140 initially failed at 271 passed / 10 failed because the JSON-parsed schema version was compared without numeric normalization; trace-store failures were downstream. The loader now normalizes the version before checking support. [Run #142](https://github.com/airanpaku-commits/main/actions/runs/50721181909) verifies the fix commit: Godot 4.4.1, all workflow steps successful, **289 passed / 0 failed**. This verifies recorder schema and migration tests, not participant-facing prediction or transfer.


## Session 56 — Forecast capture integration gate (2026-12-21)

The player-facing vibration task already requires categorical forecasts for cable, weight and isolated panel, but those predictions remain only in scene-local memory. SessionEventRecorder schema v2 now supports categorical forecasts without inventing probabilities, and SessionRecordingSession provides an explicit recording-consent gate. The next step is a narrow scene integration: opt-in recording, forecast-before-outcome ordering, exact target coverage, no inferred confidence, and separate persistence consent. This is measurement infrastructure, not evidence of player understanding, transfer or enjoyment. See [Session 56 devlog](devlog/2026-12-21-session-56.md).

[Run #143](https://github.com/airanpaku-commits/main/actions/runs/50721250700) completed successfully: Godot 4.4.1, **289 passed / 0 failed** in the decoded job log. It predates the latest documentation HEAD; do not claim the current HEAD is covered by that run.


## Latest verification — 2026-12-21 (Session 57)

- [Run #144](https://github.com/airanpaku-commits/main/actions/runs/50727963988), code/test commit `0b6675a`: job and all workflow steps succeeded; decoded log confirms Godot 4.4.1, **289 passed / 0 failed**.
- Current HEAD at inspection was `9f1d2bb`, after documentation-only commits; Run #144 does not cover that later HEAD.
- Session 57 made no runtime changes. The next engineering gate is the explicit opt-in scene-level recorder adapter, not an AI resolver or automatic persistence. See [Session 57 devlog](devlog/2026-12-21-session-57.md).
