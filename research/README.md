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
