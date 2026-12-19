# Research Log

関連研究・技術・作品を調べ、Beyond Fixed Rulesとの関係や残された問いを記録する。

## 初期調査候補

### Unbounded: A Generative Infinite Game of Character Life Simulation
- Project: https://generative-infinite-game.github.io/
- Paper: https://mlanthology.org/iclr/2025/li2025iclr-unbounded/
- 概要：ゲームメカニクス、シナリオ、キャラクター間の相互作用などを生成する、生成型のゲーム環境。
- 関連性：ゲームを構成する要素や展開を動的に生成する点で、テーマに近い。
- 今後確認したいこと：生成された仕組みの持続性、プレイヤーの介入余地、ゲームとしての面白さや評価方法。

### Real-Time World Crafting
- Paper: https://wordplay-workshop.github.io/pdfs/15.pdf
- Code: https://github.com/austin-the-drake/real-time-world-crafting-wordplay-demo
- 概要：自然言語の指示を解釈し、ゲーム内オブジェクトの振る舞いを実行可能な形に変換するアプローチ。
- 関連性：固定レシピに限定されないオブジェクトの振る舞いや相互作用を扱う。
- 今後確認したいこと：生成可能な振る舞いの範囲、衝突や矛盾の処理、状態の永続化。

### Player-Driven Emergence in LLM-Driven Game Narrative
- Research: https://www.microsoft.com/en-us/research/publication/player-driven-emergence-in-llm-driven-game-narrative/
- 概要：LLMを用いたNPCとの対話から、プレイヤー主導の物語上の創発を調査する研究。
- 関連性：事前に固定された展開から外れるゲーム体験を扱う。
- 今後確認したいこと：物語生成にとどまらず、ゲームルールや世界状態の変化へどう接続できるか。

### AIIDE
- Community: https://aiide.org/
- 概要：人工知能とゲームに関する研究コミュニティ・学会。
- 関連性：関連研究や研究者、イベントを継続的に追うための情報源。

### PROCJAM
- Community: https://www.procjam.com/
- 概要：Procedural Generationに関するコミュニティ・イベント。
- 関連性：生成システムとゲームデザインの実践例を知るための情報源。

## 調査メモの書き方

各項目について、可能な範囲で次を記録する。

- 何を実現しているか
- どの要素が事前定義され、どの要素が動的に生成されるか
- ゲーム内の状態やルールにどのような影響を与えるか
- プレイヤーの判断・介入余地はどこにあるか
- 技術的な制約とゲームデザイン上の課題
- この活動に取り入れられそうな点、まだ分からない点

※ここに挙げた候補は活動開始時点の調査リスト。内容の詳細な検証や最新状況の確認は、個別の調査記録で行う。


## 2026-12-19 — 動的ワールドモデルとゲーム体験評価の調査

### 調査した公開研究
- **[From Pixels to States: Rethinking Interactive World Models as Game Engines](https://arxiv.org/abs/2607.14076)**（2026-07-15投稿）
  - インタラクティブな世界モデルには、行動に従う相互作用、長期に持続する結果、リアルタイム性が必要という問題設定。
  - 本プロジェクトへの示唆：見た目の変化や一時的な文章生成だけでなく、状態遷移の持続性と因果的一貫性を独立に評価する必要がある。
- **[Multiplayer Interactive World Models with Representation Autoencoders](https://arxiv.org/abs/2607.05352)**（2026-07-06公開）
  - 複数プレイヤーの行動系列を条件として、複雑な物理相互作用を持つ環境の整合性を扱う。
  - 示唆：複数主体の行動が同じ世界状態に与える影響は、将来の拡張課題。現段階でマルチプレイヤー化する優先度は低い。
- **[GameCraft-Bench](https://arxiv.org/abs/2606.17861)**（2026-06-16投稿）
  - Godotを含む実ゲームエンジン上でのゲーム生成を、実行・操作によって検証するベンチマークを提示。
  - 示唆：コードや提案形式が正しいことと、プレイヤーが実際に経験する挙動が成立することは別。将来は実プレイ操作を評価に含めるべき。
- **[GUI Agents for Continual Game Generation](https://aclanthology.org/2026.findings-emnlp.1100/)**（Findings of EMNLP 2026）
  - 生成したゲームをGUIエージェントが操作し、期待する振る舞いをプレイ中に検査するPlaytestArena / Play2Codeを報告。
  - 示唆：ゲームの評価は静的コード検査だけで完結しない。ただし、この研究は主にゲーム生成・改善の評価であり、未知のゲームルールがプレイ中に創発することの証明ではない。
- **[Multiverse Mechanica](https://openreview.net/pdf?id=5Q8r8ZubAH)**（ICLR 2026）
  - ゲームメカニクスを因果的・反事実的な推論対象として扱うテストベッド。
  - 示唆：相互作用の妥当性を単なる自然言語のもっともらしさではなく、「その原因がなければ結果が変わったか」という反事実で検査する方向が有望。

### 今回の考察
既存研究には、ゲーム世界生成、動的な世界モデル、因果的なメカニクス学習、GUIによるプレイテストなど複数の隣接領域がある。したがって「AIがゲーム内容を生成する」だけでは独自性になりにくい。

本活動で差別化すべき問いは、**開発者が事前に列挙していない相互作用が、プレイ中に新しい状態・因果関係として成立し、その結果が後続の判断や攻略可能性を変えるか**である。さらに、その変化がプレイヤーに新しい発見や選択肢をもたらすかを評価しなければならない。

### 限界
今回は公開された要旨・書誌情報を中心に調査した。論文本文、実装、実験条件の詳細比較までは未確認。各研究の主張を本プロトタイプで再現・検証したわけではない。


## 2026-12-19 — 因果的一貫性とプレイヤー体験の評価

### 調査した研究・公開情報
- [GameCraft-Bench](https://arxiv.org/abs/2606.17861)（2026-06-16投稿、ICLR 2026採録情報あり）：Godotを含む実エンジンで140タスクを実行・操作して評価。ゲームらしい見た目やコードがあっても、完全なインタラクション・視覚的フィードバック・一貫したゲームプレイに失敗することを報告。
- [Multiverse Mechanica](https://openreview.net/pdf?id=5Q8r8ZubAH)（ICLR 2026）：ゲームメカニクスを因果的・反事実的推論として扱い、因果グラフ付きのプレイ可能なテストベッドを提示。
- [From Gameplay Traces to Game Mechanics](https://arxiv.org/abs/2602.00190)（2026-01-30投稿）：LLMによるルール推定で、直接ルール生成より構造的因果モデルを経由する方法が一貫性を改善する傾向を報告。
- [Playing the Imitation Game](https://arxiv.org/abs/2602.14254)（2026-02-15投稿）：生成コンテンツの実際の作者だけでなく、プレイヤーが誰の作品だと信じるかが体験評価に影響しうると報告。
- [Player Perceptions of Generative AI in Games](https://www.youtube.com/watch?v=1NeafxIezeg)（CHI PLAY 2026発表、2026-09-17公開情報）：Steamレビュー508,192件の分析を紹介し、生成AI使用の開示とプレイヤーの受け止め方の関係を調査。

### Beyond Fixed Rulesへの示唆
1. 相互作用のもっともらしい説明文だけでは不十分。原因・中間状態・結果の依存を反事実テストで確かめる。
2. 結果が一度の演出で消えず、後続の操作や選択肢に残ることを評価する。
3. 自動テストで因果整合性を確認し、プレイヤーの発見・面白さ・主体感は別途プレイ評価する。
4. AIを使用した事実そのものを価値とみなさず、プレイヤーが得る新しい行動可能性を評価する。

### 限界
各研究の公開要旨・公開ページ・発表概要を確認したもので、全文の詳細な再現やデータセット再解析は未実施。異なるタスク・プレイヤー集団の結果を本プロトタイプへそのまま一般化しない。


## 2026-12-19 — 因果推論とプレイ評価の調査

GUI Agents for Continual Game Generation（EMNLP Findings 2026）を確認。PlaytestArenaは200のブラウザゲーム生成タスクを8ジャンルにわたり、GUIから実際にプレイして行動ルーブリックを判定する。生成コードやビルド成功だけでは、プレイ時の失敗を検出できないという示唆がある。

From Gameplay Traces to Game Mechanics: Causal Induction with Large Language Models（2026-01-30）は、ゲームプレイ観測から直接ルールを生成する方法と、構造的因果モデルを先に推定してからルール化する方法を比較。後者の方が整合的なルールに寄与したと報告する。Beyond Fixed Rulesでも、作用の文章説明だけでなく、前提状態・中間状態・結果状態を明示する評価が必要。

Agentic PCG（2026-10-20改訂）とGame-Creation-Agents（2026-10-12）は、ツール利用や決定的テスト、GUI確認を組み合わせる実装参考として記録。ただし制作工程の自動化と、プレイ中に未知の因果関係を創出する研究課題は同一ではない。


## 2026-12-19 — 因果推論ベンチマークと介入評価

### 新規調査
- [CausalGame: Benchmarking Causal Thinking of LLM Agents in Games](https://proceedings.mlr.press/v306/chen26l.html)（ICML 2026、PMLR 306）：14のゲーム設定で、エージェントに実験計画・観測収集・解答説明を行わせる。論文要旨は29のフロンティアLLMが必要な因果関係を安定して回復できなかったと報告。示唆：自由文のもっともらしさを因果推論の成功と扱わず、介入と対照を評価に含める。
- [Multiverse Mechanica](https://proceedings.iclr.cc/paper_files/paper/2026/hash/f9bc7653cf176075e88203d1e83e8c65-Abstract-Conference.html)（ICLR 2026）：ゲームメカニクス学習を因果的な反事実推論として形式化し、因果DAGとプレイ可能なテストベッドを提供。示唆：因果的一貫性と反事実依存を独立に記録する。
- [From Gameplay Traces to Game Mechanics](https://arxiv.org/abs/2602.00190)（2026-01-30）：観測から直接ルールを生成する方式と、SCMを経由する二段階方式を比較。示唆：候補を構造的な原因・結果へ分解してから実行可能提案にする。

### 判断
現行の多段階因果連鎖は、条件分岐と提案をテストコード内で手作成している。したがって、未知の因果関係を発見した証拠ではない。次にAIを接続するより、まずmatched intervention harnessを作る。Treatment、Control、Negative Controlを同じ初期状態から実行し、snapshot・履歴・revision・下流操作可否を比較する。

### 比較する方式
1. 現行MockResolver（既知の個別ルール）
2. pair-specific recipeを持たないproperty-only決定論的ベースライン
3. 将来の候補resolver（無料・ローカル実行経路が確認できた場合のみ）

既知の3組み合わせをknown setに置き、別のオブジェクトペア・性質組み合わせをhold-outとして固定する。生成候補の説明だけでは成功とせず、介入と反事実の差、状態の持続、一般化を別々に採点する。

### 実施した作業
- Experiment 002のプロトコル文書を追加。
- 受入基準、データ記録項目、漏洩防止、制約、次の判断ゲートを明文化。
- 今回はコード変更・新規テスト実行・AI評価は行っていない。

### 最新CI確認
[Run #14](https://github.com/airanpaku-commits/main/actions/runs/50371971706) のjob testはcompleted/success。jobログでGodot 4.4.1、Project Import、Main Scene Smoke Test、Domain Testsを確認し、最終集計 74 passed, 0 failed を確認。最新のActions一覧は計14 runで、#14が最新。今回のプロトコル文書追加コミットに対するCIは未実行。

### 未解決事項
- 汎用の作用プリミティブをどこまで許すと、暗黙の固定レシピになるか。
- hold-outの選び方と評価者による期待結果の漏洩をどう防ぐか。
- 因果的に正しい相互作用がプレイヤーにとって面白いとは限らない。
- AIモデルは未接続であり、モデル能力の評価は未実施。

### 次の作業
1. 同一初期snapshotからworldを複製・再初期化できる実験ハーネスを実装。
2. Treatment / Control / Negative Controlを機械的に実行し、遷移差分と下流action availabilityを記録。
3. 既知セットとhold-outを分離し、property-onlyベースラインで評価。
4. その後にのみ、費用のかからない候補resolverを検討する。


## 2026-12-19 — CausalGameの一次情報確認と評価設計への反映

[PMLR公式掲載ページ: CausalGame](https://proceedings.mlr.press/v306/chen26l.html) を再確認。ICML 2026のProceedings of Machine Learning Research volume 306に掲載された論文で、14のゲーム設定に選択バイアス、測定ノイズ、隠れ交絡を組み込み、29のフロンティアLLMを評価したと要旨に記載されている。要旨は、対象モデルが必要な因果関係を安定して回復できなかったと報告する。

Beyond Fixed Rulesへの適用は限定的に行う。小規模な自作ベンチマークがCausalGameと同等の因果推論評価を提供するとは主張しない。ただし、(a)説明文だけを採点しない、(b)介入と対照を明示する、(c)測定対象と期待結果をresolverから分離する、(d)ホールドアウトと隠れた答えを分離する、という設計原則を採用する。

また、[From Gameplay Traces to Game Mechanics](https://arxiv.org/abs/2602.00190) は観測からの直接ルール生成と、SCMを先に推定する二段階方式を比較している。Beyond Fixed Rulesでは、まず候補因果モデルを構造化し、状態適用は独立した決定論的検証器に委ねる案を引き続き検討する。

今回の確認は公式要旨・書誌情報に基づく。論文全文の再解析やベンチマーク再現はしていない。


## 2026-12-19 — Causal discovery evaluation implications

Rechecked the official CausalGame PMLR page and project site. CausalGame evaluates active experimental design, observation collection, and causal explanation across 14 scenarios with hidden confounders, selection bias, and noisy measurements. Its reported results caution against treating fluent causal explanations or surface-level outcome success as evidence of causal reasoning. This supports keeping intervention design, counterfactual specificity, and explanation quality as separate metrics in Experiment 002.

Sources:
- https://proceedings.mlr.press/v306/chen26l.html
- https://causalgame.github.io/

Also rechecked *From Gameplay Traces to Game Mechanics: Causal Induction with Large Language Models* (2026-01-30). Its abstract compares direct VGDL rule generation with a two-stage SCM-first approach; the latter reports closer agreement with ground-truth mechanics in its evaluated settings. This is a useful design precedent, not evidence that the current prototype can infer mechanics.
- https://arxiv.org/abs/2602.00190


 
## Causal discovery and experiment design (2026-12-19)
- [Causal Discovery Bench](https://arxiv.org/abs/2611.09934), 2026-10-13. A configurable sandbox evaluates sequential experimental design, resource-aware exploration, and causal discovery. The abstract attributes 94.5% of analyzed agent errors to experimental design rather than inference, and reports benefits from basic statistical tools. Relevance: validate matched-trial construction and intervention selection before evaluating a complex resolver. This benchmark does not directly evaluate game-mechanic generation or player experience.
- [CausalGame](https://proceedings.mlr.press/v306/chen26l.html), ICML 2026 / PMLR 306. Fourteen game settings incorporate selection bias, noisy measurements, and hidden confounders; the paper reports that 29 frontier LLMs did not reliably recover the required causal relationships.
- [From Gameplay Traces to Game Mechanics](https://arxiv.org/abs/2602.00190), 2026-01-30. Compares direct rule generation from traces with an SCM-first approach; the latter produced more consistent recovered rule descriptions in the reported evaluation.
undefined

## 2026-12-19 — Discovery-in-games and mechanism understanding

### DiG-bench: Discovery in Games
- https://arxiv.org/abs/2608.12593 (posted 2026-08-12)
- The abstract describes 70 independent games with unknown transformation rules and unknown win conditions. 21 are public and the rest are held private for secure evaluation. All 70 were solved by at least one human on first attempt; difficulty tiers challenge increasingly capable agents.
- Relevance: this is closer to the intended player experience than asking a model to explain a known rule. The player must discover a rule through interaction and use it to solve an unknown objective. It also demonstrates a practical public/private evaluation split.

### Lab-Games: Experimental Discovery with Exact Mechanism Ground Truth
- https://arxiv.org/abs/2612.09581 (posted 2026-12-06)
- The abstract describes six CPU-only environments with partial rulebooks, bounded exploration, replayable logs, and exact evaluator-side mechanism ground truth. It separates task score from an understanding score based on predicting engine outcomes.
- Relevance: a successful final action is not proof that the agent discovered the mechanism. Replay traces and held-out prediction help distinguish understanding from luck or prior knowledge.

### Design correction for this repository
The repository is public, so answer keys committed here cannot be secret. A hash is an integrity commitment, not confidentiality. Public cases can support transparent regression only; private generalization claims require a separately controlled evaluator and ground-truth store. This distinction is recorded in [Discovery Benchmark v1](../experiments/exp-001/discovery-benchmark-v1.md).

### Limitations
This review used public abstracts/project pages and did not reproduce either benchmark. These studies do not show that the current Godot prototype discovers mechanics or produces enjoyable player experiences.


## 2026-12-19 — Player-facing discovery and playtestability

### GUI Agents for Continual Game Generation
- https://aclanthology.org/2026.findings-emnlp.1100/
- PlaytestArena is described as 200 browser-based game-generation tasks across eight genres, paired with expected in-play behavior rubrics and an independent GUI judge. Play2Code uses a rubric-blind GUI playtester to produce gameplay traces and feedback.
- Relevance: a runnable artifact is not necessarily playable or successful. The prototype needs a player/action/observation loop and evaluation based on actual play.

### Providing Rapid Design Feedback for 3D Obstacle Course Games Using Constrained Solvability Queries
- https://automaton-media.com/articles/newsjp/20261209-483610/ (reported 2026-12-09; secondary coverage of SIGGRAPH Asia research)
- The report describes constrained search over routes in 3D obstacle courses, including discovery of unintended shortcuts and design feedback from those paths.
- Relevance: evaluate the action possibilities a world affords, including unintended routes, rather than only checking intended state transitions.

### Player Discretion is Advised: Designing for Rule-Changing Play
- https://hcirxiv.org/2026.chi.1426/ (CHI 2026)
- The paper identifies design themes around opening up rules/parameters, surfacing internal rules, and leaving room for internal goals so players can author their own play practices.
- Relevance: player agency and authorship may be a more direct route to the project goal than AI-generated rules alone.

### People use fast and flat simulation to reason about new games
- https://www.nature.com/articles/s41586-026-10722-1
- The paper reports studies with over 1,000 participants and 121 two-player strategic board games, studying how novices reason about unfamiliar games.
- Relevance: human first-play behavior is required evidence; machine solvability cannot substitute for player discoverability.

### Resulting design decision
A small deterministic room, "The Listening Span", will test whether qualitative vibration cues support a player-generated hypothesis, prediction on a different arrangement, and downstream route creation. This is a design hypothesis only; no scene or human study exists yet. See [Micro-scenario 001](../experiments/exp-001/micro-scenario-001-listening-span.md) and [session devlog](../devlog/2026-12-19-session-13.md).

### Limitations
Sources were reviewed at abstract/article level and were not reproduced. The obstacle-course item is secondary coverage. No claim is made that this prototype's proposed experience is unprecedented or validated.


## 2026-12-19 — Player-authored affordances and causal transfer

- [Player-authored affordances, curiosity, and causal transfer](player-authored-affordances-and-causal-transfer.md)：empowerment、LLMによる物語上の創発、好奇心とフィードバック設計の研究を比較し、行動可能性拡張を独立評価軸として提案。
- 今回は公開要旨・研究ページを確認した範囲。全文再解析・再現実験・人間プレイテストは未実施。


## 2026-12-20 — Player-created goals and diegetic affordances

- Added [Diegetic topology interaction design gate](../experiments/exp-001/diegetic-topology-interaction.md).
- Reviewed Todd et al., [Novel Goal Creation and Evaluation in Open-Ended Games](https://escholarship.org/uc/item/02p8r395) (2025), which studies human-generated Minecraft goals and considers familiarity, concreteness, and complexity. This cautions against treating raw action-space size as a proxy for meaningful player-authored goals.
- Also rechecked [Goals as reward-producing programs](https://www.nature.com/articles/s42256-025-00981-4) (2025-02-21) and [People use fast and flat simulation to reason about new games](https://www.nature.com/articles/s41586-026-10722-1) (2026-07-15). Together they motivate executable goal evaluation and legible mechanics that novices can mentally simulate.
- Decision: test a tangible loose-cable-end attachment interaction rather than a graph editor, target-specific buttons, AI-generated rules, or free-text goal generation.
- No interaction code or human data exists yet. This is a design hypothesis; the papers were not reproduced.


## Physical cable reciprocity audit (2026-12-20)

Before mapping diegetic cable attachment to the generic graph, an inconsistency was found: the current graph and signal model are directed, while the proposed cable has no modeled one-way mechanism. See [reciprocity audit](../experiments/exp-001/reciprocity-audit.md). The passive-cable prototype should use one undirected physical edge with symmetric traversal unless an explicit non-reciprocal component is introduced. This is a design correction, not a completed implementation or playtest.
