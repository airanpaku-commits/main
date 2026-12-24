# Experiment 001 — 未定義のオブジェクト相互作用

## 上位目標との関係

この実験は、活動全体の最終目標である「これまでのゲームでは実現できなかったユーザー体験を創出する」ための技術的な探索の一部である。未定義の相互作用を成立させること自体をゴールとはせず、それによって従来にない発見・判断・遊び方が生まれる可能性まで、後続の実験で評価する。

## 目的
開発者が個別の組み合わせを事前に定義していないオブジェクト同士の相互作用を、AIによって解釈・成立させられるかを検証する。AIによる文章生成ではなく、ゲーム内の状態が実際に変化し、その変化が後続のプレイに残ることを重視する。

## 検証する問い
> オブジェクトの性質と現在の状況をもとに、事前定義されていない相互作用を、ゲームとして一貫性を保ちながら成立させられるか？

## 仮説
**仮説（未検証）：** オブジェクトの性質・状態・周囲の環境を構造化してAIに渡し、結果を制約付きの状態更新として受け取ることで、個別の組み合わせをすべてハードコードせずに相互作用を生成できる可能性がある。ただし、生成結果の一貫性、悪用耐性、ゲームとしての面白さは別途検証が必要。

## オブジェクト例
- 水：液体、導電性あり
- 金属板：導電性あり、硬い
- 電池：電力を供給できる、残量がある
- 木材：可燃性あり
- ロープ：引っ張る・結ぶことができる
※上記は実験用に設定する仮の性質であり、最終仕様ではない。

## 比較する方式
1. 固定ルール方式：相互作用をあらかじめ個別に実装する。
2. AI解釈方式：オブジェクトの性質と状況をAIに渡し、相互作用を提案させる。
3. 併用方式：基本ルールは固定し、未定義の相互作用だけAIに解釈させる。

## 評価観点
- 成立性：事前定義していない組み合わせに対して結果を返せるか。
- 妥当性：オブジェクトの性質や状況と矛盾しないか。
- 状態の持続性：生成された結果が後続の操作に反映されるか。
- 一貫性：同じ状況で結果が大きく矛盾しないか。
- 悪用耐性：無制限な資源生成や状態破壊が起きないか。
- ゲーム性：プレイヤーが試行錯誤する価値や発見の面白さがあるか。
技術的な成功とゲームとしての成功は分けて記録する。

## 今回は扱わないこと
- 大規模なワールドや長時間のゲーム進行
- 複雑なNPC社会や物語生成
- 完全に自由な物理シミュレーション
- AIによるゲーム全体の自律的な再設計

## 今回の実装で得たこと
- AI/Mock共通のバージョン付き提案形式を導入した。
- 提案の構造・対象参照・重複変更・古いrevisionを、状態変更前に検証する。
- ドメイン側は全変更の型・値域を検証してから一括適用する。
- 受理した変更の履歴とrevisionを記録し、古い提案の再適用による資源の二重消費を防ぐ。
- これは解釈器とゲーム状態管理の境界を整えたものであり、AIによる未定義相互作用の生成を実証したものではない。

## 次の作業
1. 現在のプロトコルで、固定ルールのない組み合わせを人手作成の提案として適用できるか確認する。
2. 固定プロパティ一覧が新しい相互作用を不必要に拒否していないかを調べる。
3. 必要に応じて、オブジェクトの性質・状態・因果関係を拡張可能なデータモデルにする。
4. その後、AI解釈器と固定ルール方式の比較実験に進む。


## 2026-12-19 — 次の検証方針

現行の状態適用層では、変更可能なプロパティが `WorldState._is_valid_value()` のmatch文に固定されている。これは不正な状態変更を防ぐ一方、新しい状態概念の導入にもコード変更を要求する。

次は、プロパティの型・値域・変更可否をデータ定義に分離し、既存の個別相互作用ルールを増やさずに新しい状態プロパティを扱えるかを検証する。未宣言属性や不正値の拒否、原子的適用、履歴・snapshotへの反映も回帰テストする。

この変更が成功しても、それだけでは未知の相互作用や新しいユーザー体験の実証にはならない。次段階では、実際にプレイヤーの選択肢や後続の攻略可能性を変える新しい因果的な相互作用を作れるかを別途評価する。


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


## 2026-12-19 — 動的プロパティ登録テストの完了確認と次の研究課題

### 今回の問い
前回追加したデータ駆動プロパティ登録はCIで実際に通ったか。また、次に何を検証すれば「状態の拡張」から「新しい相互作用・体験」へ進めるか。

### リポジトリ・CI確認
- リポジトリの最新コミット群を確認。最新記録コミットは `604142af69e0e606a69d8c10f85e785c22cc7992`。
- テスト追加コミット `ef24ac1b9664b111e78e63a28d80b4f740be21db` を対象とする [GitHub Actions Run #11](https://github.com/airanpaku-commits/main/actions/runs/50337809089) のjob `test` は completed / success。
- jobログを取得し、Godot 4.4.1で Project Import、Main Scene Smoke Test、Domain Testsが実行されたことを確認。
- 実ログ末尾の集計は **54 passed, 0 failed**。追加分にはデータ仕様によるプロパティ登録、既存相互作用ルールを追加しない提案適用、状態・snapshotへの永続、重複登録拒否、型制約、無効仕様拒否のテストが含まれる。
- これは動的プロパティ機構のテスト成功であり、未知の相互作用をAIが生成した証明でも、新しいゲーム体験の検証でもない。

### コード再確認で分かったこと
- `register_property()` は既存オブジェクトに対して新しい変更可能プロパティを登録できる。
- `InteractionProposal.validate_structure()` は提案形式・対象参照・重複変更・revisionを検証する。
- `WorldState.apply_result()` は全変更のドメイン検証後に一括適用する。
- 一方、`MockInteractionResolver` は水と金属、電池と金属、ロープと木材の個別条件分岐のまま。動的プロパティを使った未知の組み合わせの解釈は行っていない。
- 現在の `_is_valid_spec()` のテストは基本的な不正範囲を扱うが、min/maxの型不整合、allowed_valuesのコンテナ型・要素型など仕様定義自体の堅牢性は網羅されていない。別途テスト候補として残す。

### 関連研究の追加確認
- [GameLogicBench: Evaluating Coding Agents on Runtime Game Logic with Tick-Level State Assertions](https://arcxiv.org/abs/2609.21562)（2026-09-18）：最終状態だけでなく、実行中の各tickでルール違反を検出するGodotタスク群を提案。今回の状態遷移テストを、長期の因果的な振る舞いへ拡張する際に参考になる。
- [GameRule: a multi-agent architecture for game behavior specification](https://link.springer.com/article/10.1007/s00530-026-02629-8)（2026-09-06公開）：ゲーム挙動をDSLとエンジンバックエンドで表現する方向。ルール表現を外部化するだけでは、事前定義されたルールの置き場所を変えただけになる危険がある。
- [MORTAR: Evolving Mechanics for Automatic Game Design](https://www.raillab.org/publication/nasir-2026-mortar/nasir-2026-mortar.pdf)（GECCO 2026）：メカニクス候補をゲームへ合成し、スキル差などで評価する方向。生成された仕組みが実際のゲームにどう寄与するかを評価する必要性を示す。
- [GUI Agents for Continual Game Generation](https://aclanthology.org/2026.findings-emnlp.1100/)（Findings of EMNLP 2026）：実際にGUIからゲームを操作してルーブリックを評価する。コード・状態テストだけでプレイヤー体験を代替できない点で関連する。

### 検討した次の選択肢
1. プロパティ仕様の型検証をさらに堅牢化する。安全性の改善として必要だが、ユーザー体験への距離は遠い。
2. プロパティをデータ化しただけの汎用ルールエンジンを作る。拡張性は上がるが、固定ルールをデータへ移すだけになる危険がある。
3. 複数の状態変化が時間をまたいで連鎖し、プレイヤーがそれを発見・利用する最小シナリオを作り、技術的な因果一貫性とプレイ上の価値を分けて評価する。

### 判断
次は3を優先する。新しい状態プロパティを増やすこと自体よりも、相互作用の結果が後続の状態・選択肢に持続し、プレイヤーの行動計画を変えるかを検証する方が最終目標に近い。単にデータ駆動のルール表を増やした場合は、未定義相互作用の実現と評価しない。

### 未解決事項・制限
- 54件は自動テストであり、人間のプレイヤーが面白さ・驚き・発見を感じるかは未評価。
- AI解釈器は未接続。今回の成功はMockResolverを使った決定論的なテストによるもの。
- 研究ページ・要旨を確認した段階であり、上記論文の全文精読や再現は未実施。
- 今回はコード変更を行っていない。CI結果の確認、コード調査、関連研究の比較、次の実験方針の決定と記録を行った。

### 次の作業
- 複数段階の因果シナリオを定義し、初期状態・プレイヤー操作・中間状態・最終状態・利用可能になる新しい選択肢を明記する。
- 同じシナリオを固定レシピ方式と提案方式で比較する。
- 状態遷移の一貫性、持続性、攻略可能性の増加を測定し、最後に人間によるプレイ評価を行う。


## 2026-12-19 — スキーマ変更とrevision整合性の修正

### 今回の問い
動的プロパティ登録は提案のrevision管理・履歴と整合しているか。登録前に作成された提案が登録後の世界へ適用される競合を防げるか。

### 最新CIの再確認
- 最新完了runは [Run #11](https://github.com/airanpaku-commits/main/actions/runs/50337809089)。job `test` はcompleted / success。
- jobログ本文を取得し、Godot 4.4.1でProject ImportとMain Scene Smoke Testが成功、Domain Testsは `TEST SUMMARY: 54 passed, 0 failed` と確認した。
- ログには54件すべてのPASS行があり、動的プロパティ登録・適用・snapshot反映・重複拒否・型制約・不正仕様拒否も含まれる。
- これは今回の修正前のRun #11であり、今回のコード変更を検証したCI結果ではない。

### 発見した不具合
register_property() はプロパティ仕様と初期値を直接追加する一方、revisionを増やさずhistoryにも記録していなかった。プロパティ登録は提案が変更可能な世界のスキーマを変えるため、登録前に生成された提案の前提が登録後も有効と誤認される余地がある。これはrevisionによるstale proposal防止の一貫性を損なう。また _is_valid_spec() はmin/maxの型やallowed_valuesのコンテナ・要素型を十分に検証していなかった。

### 検討した選択肢と判断
1. プロパティ登録を初期化時だけ許可する：単純だが実行時の動的拡張を制限する。
2. 登録を世界スキーマの変更としてrevision・historyに記録する：既存の競合制御と整合し、登録前の提案をstaleとして拒否できる。
3. スキーマrevisionと状態revisionを分離する：精密だが現時点の小規模プロトタイプには複雑。

今回は2を採用。将来、並行するAI提案やセーブ互換性が必要になれば分離を再検討する。

### 実施した変更
- register_property()成功時にrevisionを1進め、登録操作をhistoryへ記録。
- 登録前revisionを持つ提案はstaleとして拒否。
- min/maxは整数仕様であること、min <= maxであることを検証。
- allowed_valuesはArrayであり、各要素が宣言型と一致することを検証。
- テストを追加：登録によるrevision更新、履歴記録、登録前提案の拒否、min型不整合、allowed_valuesの要素型不整合、非Array拒否。

### コミット
- `bbd1de851235c4d101222e81a02a95617cfe2e72` — Version dynamic property schema changes
- `ffe278a5cf332551a501e9964b5efbc8f2498e3b` — Test schema revision and property spec validation

### 検証状況
- コード変更後のRun #12（WorldState変更）とRun #13（テスト変更）がGitHub Actionsにqueuedで登録された。
- この記録時点で両runともqueued。今回追加したテストの成功件数は未確認であり、成功扱いしない。
- 実行環境でGodotをローカル実行する検証は行っていない。

### 研究上の意味と限界
今回の変更は動的スキーマと競合制御の整合性を改善する基盤修正であり、新しい相互作用の生成や新しいユーザー体験の実証ではない。MockInteractionResolverは引き続き水・金属、電池・金属、ロープ・木材の個別分岐である。

### 次の作業
- Run #12/#13の実ログを確認し、失敗時はログに基づいて修正する。
- スキーマ登録を含む連続操作でrevision/history/snapshotが一貫するか検証する。
- その後、固定レシピがない因果シナリオを作り、固定方式と提案方式を比較する。


### CI結果の確定追記（2026-12-19）
- [Run #12](https://github.com/airanpaku-commits/main/actions/runs/50360397403)：WorldState変更コミット `bbd1de8` の実行は失敗。Project ImportとMain Scene Smoke Testは成功したがDomain Testsは `51 passed, 3 failed`。失敗は登録後の新プロパティへの提案適用・状態反映・snapshot反映の3件。
- 原因：登録でrevisionが1進む設計に変更した一方、テストヘルパーが提案のbase_revisionを常に0に固定していた。実装のstale提案拒否が正しく働き、テスト側の提案が古いrevisionとして拒否された。
- [Run #13](https://github.com/airanpaku-commits/main/actions/runs/50360402986)：テストヘルパーに任意revision指定を追加したコミット `ffe278a` の実行はsuccess。実ログでProject Import、Main Scene Smoke Test成功、Domain Tests `60 passed, 0 failed` を確認。
- Run #13のログには新規テストとして、登録時のrevision進行、history記録、登録前提案のstale拒否、min型不整合拒否、allowed_valuesの型・コンテナ検証がPASSで記録されている。
- Run #12の失敗を隠さず記録する。修正はテストヘルパーであり、stale拒否の実装を弱める変更はしていない。


## 2026-12-19 — 多段階因果連鎖の実行可能性テスト

### 問い・仮説
動的プロパティと提案適用境界を使い、初期状態では利用できない結果が、中間状態の持続を条件として段階的に可能になることを表現できるか。未知の相互作用生成そのものではなく、因果連鎖を状態遷移として記録・検証できるかの実行可能性テストと位置付ける。

### 実験
- 木材に heat_level、ロープに tension、金属板に released を実行時登録。
- 第1段階で木材の加熱状態を変更。
- 第2段階は保存された加熱状態が条件を満たす場合だけロープ状態を変更。
- 第3段階はロープの中間状態が存在する場合だけ金属板の結果状態を変更。
- 対照ケースでは加熱前の状態から第2段階へ進めないことを確認。

### 判断・限界
各提案と条件判定はテストコード内で手作成しており、相互作用の意味解釈や生成は実証しない。条件分岐も実験ハーネス側に存在する。したがって「新しい攻略法が生成された」「プレイヤー体験が改善した」とは評価しない。今回確認するのは、未知の状態プロパティを含む複数段階の変更がrevision・履歴・提案検証を通じて持続するための基盤があるかである。

### CI・未確認事項
- 追加テストコミット: 127c50270cea7f6a1bdb8987b98e43ebc93614d2。
- このコミットに対するGitHub Actionsは今回の記録時点で結果未確認。テスト件数・成否を推測しない。
- 先行Run #13は60 passed, 0 failed。今回の追加テストを含まない。

### 次の作業
手作り提案を越え、入力状態とオブジェクトの性質から候補作用を導く汎用の提案生成手段を検討する。固定レシピの単なるデータ化を避けるため、held-out object/property combinationと反事実対照で一般化を測る。


### 追加CI結果の確定（2026-12-19）
- [Run #14](https://github.com/airanpaku-commits/main/actions/runs/50371971706) は因果連鎖テスト追加コミット 127c50270cea7f6a1bdb8987b98e43ebc93614d2 を対象に completed / success。
- job test の実ログでGodot 4.4.1、Project Import、Main Scene Smoke Test成功、および TEST SUMMARY: 74 passed, 0 failed を確認。
- 新規テストでは3つの状態プロパティ登録、3段階の状態遷移と履歴保持、前提状態を欠く対照ケースで後続遷移が拒否されることを確認。
- これは手作り提案による状態遷移の実行可能性確認であり、一般的な相互作用生成・AI解釈・プレイヤーによる発見や面白さの証拠ではない。


## 次段階：因果発見の検証プロトコル
[Experiment 002](causal-discovery-protocol.md)を策定した。現行の手作り因果連鎖テストは状態の持続性を示すが、因果発見能力を示さない。次は同一初期状態からの介入・対照・負の対照を組み合わせ、固定例を除いたhold-outで候補作用の一般化を測る。プロトコルは未実装・未実行であり、結果はまだない。


## 2026-12-19 — Clone isolation failure and correction

The first deep-clone CI test found a nested-history alias: Run #16 ended with 84 passed / 1 failed. The exact failing assertion was that mutating `clone.history[0].changes[0].value` must not change the source. Project import and main-scene smoke test passed; the domain test job failed.

The implementation was corrected to recursively copy nested Dictionaries and Arrays explicitly, and the test was strengthened to assert that both the source and sibling clone retain the original nested history value. The previous sibling equality assertion was logically weak and has been replaced.

Code commits: `884165e`, `896afe3`. Runs #17 and #18 were queued; their outcomes remain unverified. This is a regression fix for experimental isolation, not evidence of causal discovery or a new player experience.


## Correction to clone test failure analysis (2026-12-19)

The Run #16–#18 failures were caused by an incorrect history index in the test, not yet demonstrated clone aliasing. History index 0 records dynamic property registration (value 1); index 1 records the seed proposal (value 2). The test mutated index 0 to 99 but asserted it remained 2. Updated the test to mutate/check index 1. Run #17 recorded 84 passed / 1 failed; Run #18 recorded 84 passed / 2 failed. [Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311) is queued for the corrected test. Do not treat clone isolation as verified until that run's logs pass.


## Run #19 verified result (2026-12-19)

[GitHub Actions Run #19](https://github.com/airanpaku-commits/main/actions/runs/50410012311), commit `5bf8826`, completed successfully. The job step summaries show Project Import, Main Scene Smoke Test, and Domain Tests succeeded. The decoded job log confirms **TEST SUMMARY: 86 passed, 0 failed**. The corrected nested-history isolation assertions passed, including source and sibling isolation. Runs #16–#18 remain recorded as failed; the history is not overwritten. This validates the corrected clone regression test on this commit, not the causal discovery runner or player-value claims.


## 2026-12-19 — Matched-trial runner

### Question and hypothesis
Can three intervention arms be created from the same frozen world without sharing mutable state, and can the harness record the baseline each arm actually received? Hypothesis: cloning separately and capturing the pre-intervention snapshot/schema/revision/history makes basic matched-world comparisons reproducible.

### Sources and verified facts
- Current WorldState exposes `deep_clone()`, snapshot, property_specs, revision, and history.
- Current MockInteractionResolver remains three pair-specific branches (water/metal, battery/metal, rope/wood); it is not a property-only generalizer.
- CausalGame (ICML 2026 / PMLR 306) evaluates active experiment design in 14 game settings with hidden confounders, selection bias, and noisy measurements; its abstract reports 29 frontier LLMs did not reliably recover the required causal relations: https://proceedings.mlr.press/v306/chen26l.html
- CausalArena (2026-09-10) warns that rankings can shift across synthetic, semantic operational, and formula-grounded SCM families, so one small hold-out family cannot establish broad transfer: https://arxiv.org/abs/2609.11897

### Alternatives and decision
Considered adding an AI resolver, creating a property-to-effect lookup table, or first implementing a matched-trial harness. Chose the harness: AI or a lookup table would add a candidate mechanism before the evaluation conditions are reliable. No paid API or external service was used.

### Exact changes
- Added `scripts/matched_trial_runner.gd`: validates three required Callable arms; creates an independent deep clone per arm; records pre-intervention snapshot, schema, revision, history; invokes each callback with only its WorldState.
- Added `_test_matched_trial_runner_isolates_intervention_arms()` to the Godot test runner. Treatment sets wood.heat_level, Control is a no-op, and Negative Control changes wood.wet. Tests compare initial snapshots/schema, arm-specific changes, object independence, and frozen baseline isolation.
- New commits: `83b9d99` (runner) and `f98739e` (tests).

### Verification
At the start of this session, Actions API listed 19 runs; Run #19 was latest and completed successfully. Its job log was fetched and independently confirms Godot 4.4.1 and `TEST SUMMARY: 86 passed, 0 failed`. That result predates the new runner and tests. The new commits' CI result is not yet verified; no pass count is claimed for them.

### Failures, limitations, unresolved questions
- No local Godot execution was available in this run; syntax/runtime validation is delegated to GitHub Actions and remains pending.
- Callable arms are still arbitrary experimenter-authored procedures. This harness does not infer an interaction, validate semantic plausibility, prevent callbacks from embedding recipes, or demonstrate novelty.
- No answer-key isolation or frozen hold-out registry exists yet.
- A single manually designed negative control is not sufficient to establish general causal identification.
- Player value and actual playability remain unmeasured.

### Next step
Inspect the Actions run triggered by the test commit and fix any failure. If it passes, replace unrestricted Callables with a constrained declarative intervention format and separate public resolver input from evaluator-only expected outcomes. Then freeze diverse hold-outs before implementing a property-only candidate generator.


## Matched-trial runner CI result (2026-12-19)

[GitHub Actions Run #21](https://github.com/airanpaku-commits/main/actions/runs/50418001426), commit `f98739e27356f23b09c5897550c70221ceca10b9`, completed successfully. Job `test` and its Project Import, Main Scene Smoke Test, and Domain Tests steps all completed successfully. The decoded job log confirms Godot 4.4.1 and **TEST SUMMARY: 97 passed, 0 failed**. New matched-trial assertions for the three callable arms, equal initial schema, frozen-baseline isolation, and independent world instances appear as PASS lines. Run #20 for the runner-only commit was still in progress at the latest query; Run #21 covers the runner plus test changes. This is a code/test result only; later documentation commits were not independently tested. No failures occurred in Run #21, so no fix/retry was needed.


## 2026-12-19 — Blind resolver interface

Added a candidate-facing trial path that calls the resolver with a cloned snapshot and per-arm public context only. The runner does not pass arm labels or expected outcomes as arguments, validates the returned proposal, and records each arm's result snapshot/revision/history. Tests cover treatment, no-op control, unrelated negative control, absence of evaluator-only keys in the supplied context, and baseline isolation.

This is an interface contract, not a security boundary or evidence of causal discovery. The resolver Callable can capture external state; expected outcomes are not yet stored in a separately permissioned evaluator process. New CI is pending.



## 2026-12-19 — Deterministic vibration model v0

Added `prototypes/exp-001-godot/scripts/vibration_model.gd`, a directed graph signal-propagation model. Each node's response depends on mass, stiffness and damping; each directed edge applies a coupling factor. The model returns received amplitudes and strongest paths.

This is a deliberately simplified deterministic test substrate, not a full physics simulation. It does not model phase, interference, continuous-time dynamics, geometry or conservation laws. It is not yet connected to the Listening Span scene or player input.

Tests cover multi-hop connected transmission, disconnected nodes, attenuation, damping, frequency mismatch, natural-frequency calculation, and invalid input. [Run #34](https://github.com/airanpaku-commits/main/actions/runs/50465370299) completed successfully on commit `eb3cefc`; job logs confirm **120 passed / 0 failed**, including vibration tests. CI now fails if Godot emits script-load/runtime error markers.

Several earlier commits exposed parse errors and misleading 108/0 summaries because script-load errors did not reliably fail the old test step. Those attempts are documented in Session 16 and the technical design; they are not treated as passing vibration tests.

No player-facing scene, action-observation replay, human playtest, novel use, or transfer result exists yet. Next: connect one minimal player action to this model and record deterministic action/observation/result traces, then test matched interventions and a hold-out arrangement.


## Replayable vibration action trace (2026-12-19)

A minimal `VibrationExperiment` adapter now converts a strike into an ordered action/observation trace. Automated assertions cover ordering, multi-hop reachability, disconnected-node exclusion, deterministic replay, and invalid-input rejection. The adapter is not yet connected to player input or a scene, and it does not demonstrate discovery, transfer, or player-authored uses. See the prototype README and Session 17 devlog for the verified CI result and limitations.


## Session 17 — replayable strike trace and empowerment criterion
- Added a deterministic strike adapter with action and qualitative observation events; automated CI confirms the adapter's tests are included in the 130/0 suite (Run #36).
- Updated the player-authored affordance criterion to require capability expansion and future option value, informed by creative-combination-game research.
- No scene integration, human playtest, or new affordance is yet demonstrated. See [Session 17](../../devlog/2026-12-19-session-17.md) and [player empowerment research](../../research/player-empowerment-and-agency-measurement.md).


## Session 18 — player-controlled vibration input (2026-12-19)

- Connected the strike adapter to the main scene through a frequency control and a **金属片を叩く** action.
- Added qualitative response labels for the source, two connected nodes, and one disconnected node.
- Added a session-local in-memory list of action/observation traces.
- [Run #38](https://github.com/airanpaku-commits/main/actions/runs/50475944704): all workflow steps succeeded; decoded log confirms **130 passed / 0 failed** for code commit `d009c0e`.
- This establishes a player-triggerable experiment input, not discovery or transfer. The graph and threshold are authored; only frequency is adjustable. The log is not persisted or replayable, and no human playtest was conducted.
- Next: add pre-action predictions and one controlled connection change, then test prediction accuracy and transfer before expanding the world.


## Prediction and topology intervention (2026-12-19)

The panel now collects qualitative forecasts for the cable, hanging weight and isolated panel before a strike. It compares these forecasts with the observed categories and records forecasts, comparison rows and the topology state in the session trace. A single cable-to-weight edge can be toggled and reset to baseline.

This measures forecast agreement only. It does not establish causal understanding: a player can guess or memorize the one known graph, and the absent-node-as-no-response convention is an evaluator choice. The edge toggle is a constrained authored intervention, not free construction. A hold-out topology and human playtest are still required.


## 用語
Experiment 001の用語は [プロジェクト用語辞書](../../docs/glossary.md) に統一する。実装上の相互作用、因果関係の検証、プレイヤーの行動可能性の拡張を混同しない。


## 2026-12-19 — 行動可能性拡張を独立評価する

関連研究の比較から、単なる発見数・成功数だけでなく、発見した知識がその後に可能にする行動の価値を評価する必要があると判断した。Little Alchemy 2の29,493プレイヤーの行動分析では、プレイヤーがさらに多くを作れる能力そのものを求めて探索する傾向が報告されている（[PubMed](https://pubmed.ncbi.nlm.nih.gov/37488401/)）。

今後は次を分けて記録する。
- 発見前後の到達可能な行動・状態・目標の差分
- その差分のうち、プレイヤーが理解し再現できたもの
- 未知配置への転移
- プレイヤーが自ら設定した目標の達成
- 好奇心・主体感・楽しさの人間評価

候補行動数の増加だけを成功としない。意味のない枝分かれや開発者が列挙した攻略法を数える危険があるため、説明・再現・転移と分けて評価する。現在のThe Listening Spanは固定グラフと一つの接続トグルを持つだけで、プレイヤーが新しい行動可能性を作ったことは未確認。詳細は[研究ノート](../../research/player-authored-affordances-and-causal-transfer.md)を参照。


## Player-authored goal protocol (2026-12-19)

[Player-authored goal protocol](player-authored-goal-protocol.md) defines a proposed learn → self-authored goal → hold-out transfer pilot. It separates goal authorship, mechanical reachability, player execution, causal explanation, transfer, and subjective player value. This is a design gate only: the current prototype cannot yet run it because goals are not captured, topology construction is restricted to one authored toggle, and there is no evaluator-only result store or human playtest evidence.


## Current capability audit (2026-12-19)

[Current capability audit](current-capability-audit.md) found that the existing one-edge toggle can express a response goal and its inverse, but not two materially different player-authored uses. A free-text goal field would not solve this capability gap. Arbitrary topology construction is a candidate, not an implemented feature; it needs generic constraints and a recipe audit before implementation.


## Generic topology operation specification (2026-12-20)

[Generic topology operation specification](generic-topology-operation-spec.md) defines a constrained connect/disconnect vocabulary and a scripted two-goal capability fixture. It is design-only: no runtime operation, automated test, or human playtest has been added. The fixture is intended to reject target-specific recipes and require prerequisite-removal counterfactuals.

## Generic topology graph implementation (2026-12-20)

Implemented an isolated `TopologyGraph` data structure and deterministic tests for generic directed connect/disconnect operations. The tests cover stable edge IDs, port compatibility, uniform in/out capacity, invalid-operation atomicity, two distinct scripted goal structures, an unrelated-target negative control, and prerequisite-edge removal counterfactuals.

This is a code-level capability fixture only. The graph is not wired into the player scene, and the scripted tests do not establish player-authored goals, discovery, transfer, novelty, or enjoyment. [Run #49](https://github.com/airanpaku-commits/main/actions/runs/50510965814) verifies the code/test commit: 160 passed / 0 failed in the decoded job log. Subsequent documentation-only commits were not covered.


## Diegetic topology interaction design gate (2026-12-20)

[Diegetic topology interaction](diegetic-topology-interaction.md) proposes picking up a loose cable end and attaching it to an in-world contact surface. It deliberately hides node IDs, edge IDs, port types, and graph-editor controls from the player while routing accepted/rejected actions through the generic topology validator.

This is design-only. The current main scene remains a Control-based panel; no spatial room, cable manipulation, interaction controller, or human playtest has been added. The next gate is a minimal spatial presentation and deterministic interaction-controller tests. The proposed formative pilot distinguishes cue-only from explicit generic instruction and measures explanation/transfer separately from task success.


## Runtime coupling regression (2026-12-20)

The main scene previously preserved coupling 0.8 only at initial construction. Reconnect and reset fell back to 1.0. A named constant is now used consistently, and scene-level regression checks cover reconnect and reset. Code/test commits: `12c4bdf`, `5a74a52`. Runs #72 and #73 were pending at the time of this update. See [Session 30](../../devlog/2026-12-20-session-30.md).


## Coupling transition regression — verified (2026-12-20)
The live scene now preserves coupling 0.8 on initial construction, reconnect and reset. The first patch accidentally removed the opening brace from `NODE_LABELS`, causing Runs #72–#74 to fail with **167 passed / 2 failed**. The parse error was corrected in `d86e400`. [Run #75](https://github.com/airanpaku-commits/main/actions/runs/50548093795) confirms Godot 4.4.1, all workflow steps successful, **176 passed / 0 failed**. Run #76 for later documentation is separate and was queued at the latest check.


## Port-level topology design gate (2026-12-20)

A source audit found a mismatch between whole-node graph edges and the proposed interaction with individual cable ends. The next step is to define stable port identities, per-port capacity/compatibility, connection IDs, and cable-internal transmission separately from external attachments. This prevents the controller from becoming a second hidden rules engine. The audit is design-only; see [Session 31](../../devlog/2026-12-20-session-31.md).

## Port-level topology contract (2026-12-20)

[Port-level topology contract](port-level-topology-contract.md) specifies stable component/port/connection identity, per-port capacity, symmetric compatibility, component-owned internal transfer, exact-connection detachment and an explicit projection to the existing node-level vibration model. It is a design gate only; runtime code and tests are unchanged. Run #77 remains the latest independently inspected run (176 passed / 0 failed on Godot 4.4.1), targeting dfd62a4 rather than current HEAD. See [Session 32](../../devlog/2026-12-20-session-32.md).


## Port topology implementation spike — Session 33 (2026-12-20)
- Added an isolated `PortTopologyGraph` with component-owned port declarations and internal links, per-port capacity, symmetric exact-class compatibility, external attachment IDs, exact detach, deep snapshots and a topology-only projection.
- Added regression assertions for separate cable ends, independent free ports, incompatible and occupied ports, reverse-order duplicate rejection, atomic failure, detach preserving internal continuity and snapshot isolation.
- This is not yet integrated into Listening Span. The projection does not yet provide physical node parameters for the vibration model; a separate adapter is required.
- CI for the test-runner commit was not returned at the latest check. Run #82 was still in progress for an earlier source commit and does not include the new assertions. No new test count is claimed. See [Session 33](../../devlog/2026-12-20-session-33.md).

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

Added an explicit adapter from the port graph's topology projection to the existing deterministic vibration model. Topology identity and physical parameters remain separate: callers must provide a complete, validated mass/stiffness/damping record for every projected port. The adapter does not infer material physics or supply hidden defaults.

The new integration fixture tests the complete source-contact → cable-end A → cable internal link → cable-end B → receiver-contact path, reverse propagation, coupling preservation, and separate detach counterfactuals for both external attachments. CI status is pending verification for test commit 464cd6b; do not infer success from the earlier 195/0 run. This remains a deterministic graph-level approximation, not a full mechanical solver or evidence of player discovery/transfer.

## CI verification — 2026-12-20

- [GitHub Actions Run #89](https://github.com/airanpaku-commits/main/actions/runs/50570102154), for test commit 464cd6b9c5f9fba7f8bc2738973b61df67162983, completed successfully.
- Job test and Checkout, Install Godot, Verify project import, Smoke test main scene, and Run domain tests all completed successfully.
- Decoded job log confirms Godot 4.4.1 and **210 passed / 0 failed**. This includes the adapter integration/counterfactual tests.
- Run #90 for a later prototype README documentation commit was queued at the time of inspection; it is not needed to validate the adapter code and must not be described as complete.

## Session 35 — physical input integrity

The adapter/model boundary now rejects non-finite physical parameters and signal inputs. This closes a validation hole; it does not improve physical fidelity or player experience by itself. Regression tests are added and CI is pending. See technical-design.md and devlog/2026-12-20-session-35.md.

Session 35 finite-input correction verified by [Run #94](https://github.com/airanpaku-commits/main/actions/runs/50575566815): Godot 4.4.1, **216 passed / 0 failed**, including NaN/infinity regressions. This covers code/test commit a5a48dd, not subsequent documentation commits. The current vibration equation remains a heuristic, not a calibrated SDOF response.

## Parameter identifiability audit (2026-12-20)

The current vibration model cannot uniquely identify its authored physical parameters. Scaled mass/stiffness pairs and compensating coupling/damping pairs can produce exactly equal responses; source-node parameters do not affect the initial strike response. This is documented in [Vibration parameter identifiability audit](vibration-parameter-identifiability-audit.md). New regression tests are in commit `ed9a2c8`; CI is pending. No player learning or material-discovery claim is made.



## 2026-12-20 — Player prediction experiment gate

The parameter-identifiability regression suite is verified by [Run #97](https://github.com/airanpaku-commits/main/actions/runs/50581421603): Godot 4.4.1, **220 passed / 0 failed**, with all job steps successful. The tested commit is `ed9a2c8`; later documentation commits are not covered.

Because the current vibration heuristic has exact parameter equivalences, the next player-learning target is observable outcome prediction under intervention, not unique hidden-parameter recovery. Proposed next step: a replayable matched-trial harness with pre-outcome receiver forecasts, confidence, Brier scoring, negative-control intervention and hold-out topology transfer. This is design only; no new harness or human playtest exists. CausalGame (ICML 2026) and an interactive calibration study (2024) inform the evaluation design, not prototype claims: https://proceedings.mlr.press/v306/chen26l.html ; https://ideas.repec.org/a/wly/fufsci/v6y2024i2ne177.html.


## Session 37 — spontaneous discovery before forecast scoring (2026-12-20)

Research on novice reasoning in unfamiliar games suggests that players may use bounded, shallow simulation to evaluate and act before they have played extensively. Therefore, a forecast-first UI risks turning the desired experience into a prediction quiz. Keep probability forecasts and Brier scoring as evaluator instrumentation, but place them after an unprompted first-contact phase.

The staged protocol is:
1. Unprompted exploration without a prescribed goal or forecast UI; capture hypotheses, attempted actions and self-generated goals.
2. Pre-outcome receiver forecasts and matched interventions, including negative controls.
3. A hold-out topology where the participant must transfer a principle and author a useful goal or connection.

Measure prediction/calibration separately from spontaneous discovery, transfer, perceived agency and enjoyment. No human study has been run. See [Session 37 research note](fast-simulation-and-player-discovery.md) and [devlog](../../devlog/2026-12-20-session-37.md).

Sources: Collins et al. (2026-07-15), https://www.nature.com/articles/s41586-026-10722-1 ; Lee et al. (2024-02-27), https://pubmed.ncbi.nlm.nih.gov/38295800/ ; Chen et al. (ICML 2026), https://proceedings.mlr.press/v306/chen26l.html.


## Session 38 — passive event trace before forecast UI (2026-12-20)

The next implementation gate is a passive append-only session trace. It records raw attempts separately from accepted/rejected outcomes, observations actually exposed to the player, optional participant-authored hypotheses/goals, pre-outcome forecasts and later outcome reveals. It must not prompt the player during first-contact exploration or influence simulation state.

This is deliberately **not** a full event-sourced rewrite. The current prototype is a single-player deterministic experiment; only the trace needs strict sequence, immutable payload copies, schema versioning and forecast-before-outcome ordering. Microsoft warns that full event sourcing adds complexity and should be adopted only when its benefits justify the trade-offs: https://learn.microsoft.com/en-us/azure/architecture/patterns/event-sourcing. Repeated measurement can itself affect behavior; a mixed-method ESM study reports habituation/reactivity concerns, so first-contact exploration remains unprompted: https://pubmed.ncbi.nlm.nih.gov/36174163/.

See [Session Event Trace Contract](session-event-trace-contract.md). This is a design specification only: no recorder code, tests, human study, consent flow, or replay implementation has been added. The previous verified test baseline is Run #98 (220/0); it predates Session 38 and does not verify this document.


## Passive session event recorder — Session 39 (2026-12-20)

Added a pure GDScript `SessionEventRecorder` separate from WorldState and scene code. It assigns contiguous sequence numbers, validates typed event payloads, deep-copies on append and retrieval, keeps action attempts separate from resolutions, blocks forecasts during unprompted exploration, and requires outcome events to reference one earlier forecast with the same target set. JSON export/import rebuilds and revalidates the event stream.

The recorder is an experiment instrument only. It is not connected to the scene, does not persist files, does not provide consent/export/deletion UI, and does not establish player discovery or agency. Regression tests were added; CI result is pending direct job-log inspection. See [Session 39](../../devlog/2026-12-20-session-39.md).


## Session 40 — consent-first local trace storage

The in-memory recorder is verified, but persistence is not implemented. The next gate is an opt-in local-only storage adapter with explicit save, export and delete, plus evaluator-data exclusion and failure-injection tests. See [Session Trace Storage Contract](session-trace-storage-contract.md) and [Session 40 Devlog](../../devlog/2026-12-20-session-40.md). No human study or novel experience claim is made.


## Session 41 — local trace store implementation

Added an opt-in SessionTraceStore separate from the in-memory recorder, with a local user:// filesystem adapter, staged JSON validation, replacement recovery and fresh-recorder load. The test suite now covers consent gating, round-trip equivalence, write/replacement failure preservation and path traversal. Run #110 (https://github.com/airanpaku-commits/main/actions/runs/50618887485) confirms **246 passed / 0 failed** on Godot 4.4.1. Export/delete, UI integration and platform crash-safety remain unimplemented. See Session 41 Devlog (../../devlog/2026-12-20-session-41.md).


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


## Session 48 — Validated trace discovery

Added SessionTraceStore.list_traces() and injected filesystem operations for direct-child listing and file-size inspection. Discovery accepts only valid session-ID .json names, validates each candidate through the recorder schema, and returns sorted metadata-only summaries. Malformed, unreadable and oversized candidates are diagnosed; temporary/backup, nested and invalid-name entries are excluded. A 500-entry ceiling prevents silently partial overviews, and each trace is capped at 1 MiB.

This is research-data infrastructure, not evidence of a novel player experience. Aggregate scan bytes can still approach 500 MiB in the current worst case; UI work should consider a smaller aggregate budget. CI for the implementation is pending verification. See [Session 48](../../devlog/2026-12-21-session-48.md).


### Session 48 CI result
[Run #125](https://github.com/airanpaku-commits/main/actions/runs/50669649638) verifies the discovery implementation and tests at commit c96b7a5: Godot 4.4.1, 274 passed / 0 failed in the decoded job log, with import, main-scene smoke test and domain tests successful. Runs #121–#124 failed on a GDScript type-inference parse error in the new test; the local was explicitly typed as Dictionary and the corrected run passed. The failures are retained in Session 48 devlog.


## Session 49 — Aggregate trace scan budget

Added a 16 MiB aggregate candidate-byte limit to trace discovery, retaining the 500-entry and 1 MiB per-file ceilings. Overflow returns an explicit error rather than a partial list. Added a regression test using 17 one-MiB candidates. This is bounded research-data infrastructure only; no player-facing UI or novel-experience evidence. CI is pending verification in Runs #127/#128. See [Session 49](../../devlog/2026-12-21-session-49.md).


### Session 50 — Aggregate-budget test still running
[Run #128](https://github.com/airanpaku-commits/main/actions/runs/50675568567) covers the 17-candidate aggregate-overflow regression test. At the Session 50 inspection, Project Import and Main Scene Smoke Test had succeeded, but Domain Tests were still in progress and the live log had no test summary. No result or count is claimed. Run #127 (274 passed / 0 failed) covers only the preceding code commit, not this regression test. See [Session 50](../../devlog/2026-12-21-session-50.md).

Next: verify Run #128's terminal job and decoded log, then stop expanding trace-discovery infrastructure and return to player-observable prediction and hold-out transfer.


## Session 51 — Player prediction and transfer protocol
Trace Vault feature work is paused. A proposed no-AI experiment asks participants to state a self-generated goal and predict receiver responses before a deterministic vibration outcome, make one topology intervention, predict again, and repeat on a structurally different hold-out topology. Record prediction accuracy, confidence, causal explanation, intervention choice, and transfer accuracy. This is only a protocol proposal: actual VibrationModel semantics and fixture parameters must be inspected and frozen before implementation or human testing. Run #128 for the aggregate trace-budget regression test remains in progress with no readable final log; no result is claimed. See [Session 51 devlog](../../devlog/2026-12-21-session-51.md).

## Session 52 — Explicit forecast commitment gate

The forecast selectors previously defaulted to “反応なし”, so an untouched control could be scored as a deliberate negative forecast. Session 52 adds an explicit “未予測” default and blocks execution until all declared targets have a selected forecast. Exact target coverage is validated, and four regression assertions cover untouched, complete, missing, and unexpected targets. This is a measurement-integrity correction, not evidence of player understanding or transfer. CI pending.


## Session 53 — Forecast/recorder schema boundary

The scene now elicits explicit categorical forecasts, but SessionEventRecorder's current forecast schema requires numeric probabilities. There is no defensible mapping from none/weak/medium/strong categories to probabilities, so the UI is not yet connected to the recorder. Session 53 also inspected the actual model: it is a maximum-path-amplitude graph heuristic with a target-node frequency-response multiplier, not a time-domain wave solver; observations are thresholded heuristic categories. Next: version the recorder schema to preserve categorical forecasts and optional self-reported ordinal confidence without pretending that confidence is calibrated probability. Run #130 for the Session 52 code remains in progress and its decoded log is unreadable; no test result is claimed. See [Session 53](../../devlog/2026-12-21-session-53.md).


## Session 54 — Aggregate trace budget preflight

The previous aggregate-budget implementation checked the cumulative byte ceiling while iterating and loading files. That meant up to 16 MiB of candidate content could be read and parsed before discovering the 17th MiB exceeded the budget. The regression fixture also used raw 1 MiB strings of invalid JSON; Godot's parser emitted the entire invalid line, producing multi-megabyte CI logs and obscuring useful test output.

The fix is a two-pass scan: first validate candidate names and inspect file sizes, rejecting aggregate overflow before reading any candidate; only after successful preflight are files loaded and schema-validated. The aggregate regression fixture now uses a valid JSON string with exactly the per-file size limit, and asserts that overflow causes zero candidate reads. This improves the actual resource boundary rather than merely reducing log noise. The per-file size/read TOCTOU race remains: a file can change after size inspection and before reading.

Run #131 (documentation commit f1ba614) and Run #130 (Session 52 code commit 522a0a1) were still in_progress when inspected. Their job logs contain the large malformed-fixture parser diagnostic and no terminal workflow result or TEST SUMMARY; no pass count is claimed. The new code/test commits are 98df3da and 89bde2c; their CI result is pending. See [Session 54 devlog](../../devlog/2026-12-21-session-54.md).


### Session 54 CI verification
[Run #133](https://github.com/airanpaku-commits/main/actions/runs/50714255450) verifies the preflight and zero-read regression test at commit 89bde2c: all workflow steps succeeded; decoded log confirms Godot 4.4.1 and 283 passed / 0 failed. Run #132 verifies the preflight code before the zero-read assertion at 282 passed / 0 failed. Runs #130/#131 remained in progress with unreadable giant parser diagnostics and no terminal result; no counts are claimed for them. Run #134 for the prototype README update was still in progress at this note. See [Session 54 devlog](../../devlog/2026-12-21-session-54.md).


## Verification follow-up — 2026-12-21

Run #134 (prototype README commit 8fb2ffdc2dd26bc818d6b95057f28c1145499c82) subsequently completed successfully. Job test and all workflow steps succeeded; decoded job log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #134](https://github.com/airanpaku-commits/main/actions/runs/50714304868). Run #135, triggered by the CI-recording update in the prototype README (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06), is now the latest run and was still in progress at the time of this follow-up; its Install Godot step was in progress, so no result is claimed. The successful Run #133 remains the code/test evidence for the zero-read assertion.


## Verification follow-up 2 — 2026-12-21

Run #135 (commit 17f66b5ae0075329f2cb458ac9911cb92c31ae06) completed successfully after the previous note. Job test and all steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. The log contains one expected JSON parser diagnostic from the small malformed-record fixture; the test job still completed successfully and the summary is explicit. [Run #135](https://github.com/airanpaku-commits/main/actions/runs/50714403442). The latest repository-wide run is now #136 for commit 4f7ace82cb615b8747a045590a234c65874e9c56, currently queued; no result is claimed for #136. The directly relevant code/test evidence remains Run #133 (283/0, including zero-read assertion).


## Verification follow-up 3 — 2026-12-21

Run #136 (commit 4f7ace82cb615b8747a045590a234c65874e9c56) completed successfully. Job test and all workflow steps succeeded; decoded log confirms Godot 4.4.1 and **283 passed / 0 failed**. [Run #136](https://github.com/airanpaku-commits/main/actions/runs/50714454815). Run #137 for commit 9c3f6bb08ab3aea1164e5d263428772d26886ff0 is the latest run and was queued at the time of this note; no result is claimed. Runs #133–#136 each verify the code/test tree with 283 passed / 0 failed; Run #133 is the direct evidence for the new zero-read assertion.


## 2026-12-21 — 予測記録スキーマ v2

予測記録は probability と categorical を明示的に区別する。categorical は none/weak/medium/strong と、任意の自己申告 confidence（1〜5）を保持する。confidence は確率や統計的較正値ではない。schema v1 の保存済みセッションは読み込み時に probability 型として移行し、再出力時は v2 になる。これは測定データの誠実性を守る変更であり、プレイヤーの理解・転移・面白さの実証ではない。Run #142 で Godot 4.4.1、289 passed / 0 failed を確認した。https://github.com/airanpaku-commits/main/actions/runs/50721181909


## Session 59 — Protocol correction before recorder hookup (2026-12-21)

The live UI prompts for forecasts from the beginning, while the study protocol requires unprompted exploration before the forecast task. The recorder fixes phase at construction and rejects forecasts during `unprompted_exploration`; no phase-transition API exists. Do not connect the recorder to the current UI unchanged. See [phase-transition design](phase-transition-design.md) and [Session 59 devlog](../../devlog/2026-12-21-session-59.md).

Run #145 job and all returned steps succeeded, but its job-log body was empty through the connector, so no exact test count is claimed. The last decoded-log count is Run #144: 289 passed / 0 failed on an earlier code/test commit. Current HEAD is not covered by that evidence.

### Session 61 — Phase-aware trace schema

Implemented recorder schema v3 with append-only phase changes, historical event-phase preservation, replay validation, v1/v2 loading compatibility, phase-scoped forecast outcomes, and consent-gated transition coordination. Added regression tests for valid/invalid transitions, atomic rejection, JSON round-trip, legacy migration and consent. UI phase separation is still not implemented; do not describe the current scene as unprompted exploration.


## Session 121 — 2026-12-24: CI and research boundary

Current main HEAD is `e00c6c15d2bf25f11e680c037b45238037cd01dc`; no push CI run is returned for this exact SHA. Last verified runtime/source SHA `b3b27d8485a0cbf5bd46723792983f9cc9f66a20` is covered by Run #289 (`51464381962`): 8/8 steps succeeded, decoded log 61,475 characters, Godot 4.4.1, **451 passed / 0 failed**. This result must not be represented as testing later documentation commits.

CausalGame is an ICML 2026 Oral paper in PMLR 306. Official proceedings: https://proceedings.mlr.press/v306/chen26l.html. Public benchmark README: https://github.com/CausalGame/CausalGame/blob/main/README.md. It already combines interactive causal experimentation with held-out evaluation for AI agents. The project does not establish a human participant game study. Our narrower embodied human-transfer hypothesis remains untested and must be compared with human-facing prior work before any novelty claim.

No runtime changes or tests this session. Next: room-owned consent-gated adapter, typed resolution mapping, participant-safe shared display/event DTO, room-level trace tests, then a controlled human transfer pilot.


## Session 123 — 2026-12-24

Latest repository-wide Actions run at inspection is #294 (`51491296834`): exact log summary **458 passed / 0 failed**, all 8 steps successful, Godot 4.4.1, decoded log 62,628 chars. It verifies the runtime/test tree at `68e95b2`; current main HEAD `f85875d` is a later devlog-only commit and is not claimed as tested. Source audit: observation presentation is integrated into strike display, but no live producer/session is instantiated by HeldOutRoom; drag and strike events are not yet recorded. No visible recording-consent UI or separate export UI exists. Controller errors remain free-form strings, so typed outcomes must precede room integration. No runtime changes or tests were made in Session 123. See [Session 123 devlog](../../devlog/2026-12-24-session-123.md).


## 2026-12-24 — Session 130 current baseline correction

The latest repository-wide Actions enumeration returned 315 runs. [Run #315](https://github.com/airanpaku-commits/main/actions/runs/51555068219) verifies the exact current main HEAD `32d6c081059c4fecbebe20932a1b1b8cbb3fb2f4`, not merely an earlier code commit. Its decoded Godot 4.4.1 job log reports **487 passed / 0 failed**, with all eight steps successful. Explicit participant-trace consent, allowlist, cancellation and evaluator-data exclusion assertions pass. Expected malformed-JSON negative fixtures emit parser diagnostics but do not fail the suite.

This does not validate a participant-facing Trace Vault destination adapter, human comprehension, causal discovery, topology transfer or enjoyment. Deployment target remains undeclared, and no desktop/Web destination behavior is claimed. See [Session 130](../../devlog/2026-12-24-session-130.md).


## Session 131 — 2026-12-24: latest CI and destination gate

[Run #316](https://github.com/airanpaku-commits/main/actions/runs/51564966518) is the newest repository-wide Actions run inspected. It verifies exact SHA `b8042ae162ec4a2faf32698c42a8c5e34c43a7db`: Godot 4.4.1, 8/8 steps successful, decoded log 65,297 chars, **487 passed / 0 failed**. Current main HEAD `a8ff6ea` is a later documentation-only descendant and is not claimed as tested by that run.

The run explicitly passes recording-consent refusal, accepted event capture, participant vocabulary allowlist, cancelled-vs-rejected drag semantics, separate export consent, evaluator-only data exclusion and explicit deletion checks. Malformed-JSON parser output is from a negative fixture. No destination adapter, Trace Vault UI, participant comprehension or causal-transfer evidence is covered. Deployment target remains undeclared; keep platform-specific destination implementation gated. See [Session 131 devlog](../../devlog/2026-12-24-session-131.md).


## Human transfer pilot protocol (2026-12-24)

A formative protocol for unaided causal discovery in topology A and transfer to a non-isomorphic topology B is specified in [human transfer pilot protocol v1](human-transfer-pilot-protocol-v1.md). It is protocol-only: no participant has been recruited or tested. Readiness gates include an explicit deployment target, manual consent/export/deletion checks, deterministic replay, and separation of evaluator answers from participant traces. See also [pilot technical design](human-transfer-pilot-technical-design.md).


## Session 133 — A-to-B phase reconciliation (2026-12-24)

The complete pilot sequence is explicitly defined as `discovery_a -> model_commitment -> forecast_b -> transfer_b -> finished`. Existing B `forecast_trial` is only the B transfer forecast before B intervention; it cannot replace A discovery or model commitment. The current HeldOutRoom starts its recorder in `holdout_transfer` and does not yet implement the integrated sequence or forecast gate. See [A-to-B phase contract](a-to-b-integrated-phase-contract-v1.md) and [Session 133 devlog](../../devlog/2026-12-24-session-133.md). This is a design correction, not an implementation or human result.
