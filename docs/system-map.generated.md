# System map: Repository

14 entities | lock: present (unverified)

Component IDs omit `component.`. A forbid covers the subtrees of both components.

| Component | Parent | Owns | Forbids | Statement |
| --- | --- | --- | --- | --- |
| cli_tools |  | `src/tools/**` |  | 事前登録された実行ファイルのみを実行できる。任意のexeは実行不可。 |
| engine |  | `src/engine/**` |  | ゴールサイクルの状態遷移と、状態の正本（登録簿・報告・教訓・介入履歴）を保持する。 |
| front_desk |  | `src/front/**` | planner, worker, verifier, knowledge_history | 上司役との会話専任。計画も実行もせず、枠組みへの作用はエンジンのツール経由でのみ行う。 |
| knowledge |  | `src/knowledge/knowledgeStore.ts` |  | 役割横断の記憶。分類ごとに保持し、配布タグで各役割へ渡す。検証者へは環境系のみ。 |
| knowledge_history |  | `src/knowledge/history.ts` |  | ナレッジの出どころを記録する人間用の履歴。AIの読み込み対象ではない。 |
| planner |  | `src/planner/**` | knowledge_history | 長期ゴールと進捗の番人。ロードマップ生成、短期ゴール提案、ステップ評価、ロードマップ見直しを担う。 |
| verifier |  | `src/verifier/**` | worker, planner, front_desk, knowledge_history | 大きな方向のずれの是正が役割。品質チェックは作業ステップ側の仕事であり、検証者は行わない。 |
| worker |  | `src/worker/**` | knowledge_history | 短期ゴールの実行役。実行できるのは登録済みCLIとファイル基本ツールのみ。 |

## Invariants

- `invariant.knowledge_history_human_only` (consistency): 共有ナレッジの更新履歴（出どころ）は人間が見るもので、どのAI役割の文脈にも読み込まない。

- `invariant.registered_cli_only` (security): ワーカーが実行できる外部プロセスは、台帳に登録済みのCLI実行ファイルだけである。

+2 component-local invariants

Before you edit a file, run `ael contract <file>`. To expand an id, run `ael inspect <id>`. Before you finish, run `ael check`.
