# Edit contract: src/verifier/verifier.ts

owner `component.verifier` (`src/verifier/**`) | source | boundaries enforced

## Must not import
- `component.front_desk` — declared by `component.verifier`: 上司の介入は検証者へ意図的に伝えない。
- `component.knowledge_history` — declared by `component.verifier`: 更新履歴は人間用で、AIの文脈に読み込まない。
- `component.planner` — declared by `component.verifier`: 検証者はプランナーの文脈を受け取らない。渡すのは固定基準・証拠・目的・環境系ナレッジのみ。
- `component.worker` — declared by `component.verifier`: 実行側と文脈を共有しない独立セッション。作業者の自己評価・推論過程は渡さない。

## Locked code in this file
- `src::verifier::verifier::Verifier` (lines 3–7) | component.verifier | signature locked
  - Signature: `class Verifier`

## Invariants
- `invariant.verifier_independence` (safety): 検証者は実行側と文脈を共有せず、固定した検証基準・証拠・目的・環境系ナレッジのみで判定する。参考意見は合否にもリトライ指示にも使わない。

## Verify after editing
No verifier covers this file. Run the verifiers of its component:
- `verifier::judges_only_fixed_criteria` (`tests/verifier.test.ts:4`) — invariant.verifier_independence

Decision: `decision.verifier_corrects_drift_not_quality` (via `component.verifier`)

History: `ael history component.verifier`
