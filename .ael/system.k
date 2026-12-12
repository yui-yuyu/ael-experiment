import ael
import ael.impl
import ael.ref

# Windows自律エージェントの役割構成（02-roles.md）を AEL で書く実験。
# コードはダミーの TypeScript サンプル。実物は .NET / C#。

ael.Component("front_desk") {
    title = "窓口（人格・会話）"
    statement = "上司役との会話専任。計画も実行もせず、枠組みへの作用はエンジンのツール経由でのみ行う。"
    uses = [ael.Use(ref.component("engine")) { purpose = "枠組みツール（指示・中止・応答・切り替え）の作用先。" }]
    forbids = [
        ael.Forbid(ref.component("planner")) { reason = "窓口はプランナーへ直接伝言しない。指示は状態ストア経由で届く。" }
        ael.Forbid(ref.component("worker")) { reason = "窓口はワーカーへ直接指示しない。" }
        ael.Forbid(ref.component("verifier")) { reason = "検証者の独立性を守るため、窓口から検証者へは伝えない。" }
        ael.Forbid(ref.component("knowledge_history")) { reason = "更新履歴は人間用で、AIの文脈に読み込まない。" }
    ]
}

ael.Component("engine") {
    title = "エンジン／状態ストア"
    statement = "ゴールサイクルの状態遷移と、状態の正本（登録簿・報告・教訓・介入履歴）を保持する。"
    preserves = [ref.invariant("state_store_is_truth")]
}

ael.Component("planner") {
    title = "プランナー"
    statement = "長期ゴールと進捗の番人。ロードマップ生成、短期ゴール提案、ステップ評価、ロードマップ見直しを担う。"
    forbids = [
        ael.Forbid(ref.component("knowledge_history")) { reason = "更新履歴は人間用で、AIの文脈に読み込まない。" }
    ]
}

ael.Component("worker") {
    title = "ワーカー"
    statement = "短期ゴールの実行役。実行できるのは登録済みCLIとファイル基本ツールのみ。"
    uses = [ael.Use(ref.component("cli_tools")) { purpose = "登録済みCLIの実行。" }]
    forbids = [
        ael.Forbid(ref.component("knowledge_history")) { reason = "更新履歴は人間用で、AIの文脈に読み込まない。" }
    ]
    preserves = [ref.invariant("registered_cli_only")]
}

ael.Component("verifier") {
    title = "検証者"
    statement = "大きな方向のずれの是正が役割。品質チェックは作業ステップ側の仕事であり、検証者は行わない。"
    forbids = [
        ael.Forbid(ref.component("worker")) { reason = "実行側と文脈を共有しない独立セッション。作業者の自己評価・推論過程は渡さない。" }
        ael.Forbid(ref.component("planner")) { reason = "検証者はプランナーの文脈を受け取らない。渡すのは固定基準・証拠・目的・環境系ナレッジのみ。" }
        ael.Forbid(ref.component("front_desk")) { reason = "上司の介入は検証者へ意図的に伝えない。" }
        ael.Forbid(ref.component("knowledge_history")) { reason = "更新履歴は人間用で、AIの文脈に読み込まない。" }
    ]
    preserves = [ref.invariant("verifier_independence")]
}

ael.Component("knowledge") {
    title = "共有ナレッジ"
    statement = "役割横断の記憶。分類ごとに保持し、配布タグで各役割へ渡す。検証者へは環境系のみ。"
    preserves = [ref.invariant("knowledge_history_human_only")]
}

ael.Component("knowledge_history") {
    title = "ナレッジ更新履歴"
    statement = "ナレッジの出どころを記録する人間用の履歴。AIの読み込み対象ではない。"
}

ael.Component("cli_tools") {
    title = "登録済みCLIツール"
    statement = "事前登録された実行ファイルのみを実行できる。任意のexeは実行不可。"
    preserves = [ref.invariant("registered_cli_only")]
}

ael.Invariant("registered_cli_only") {
    category = "security"
    title = "登録済みCLIのみ実行"
    statement = "ワーカーが実行できる外部プロセスは、台帳に登録済みのCLI実行ファイルだけである。"
    scope = [ref.component("worker"), ref.component("cli_tools")]
}

ael.Invariant("verifier_independence") {
    category = "safety"
    title = "検証者の独立性"
    statement = "検証者は実行側と文脈を共有せず、固定した検証基準・証拠・目的・環境系ナレッジのみで判定する。参考意見は合否にもリトライ指示にも使わない。"
    scope = [ref.component("verifier")]
}

ael.Invariant("knowledge_history_human_only") {
    category = "consistency"
    title = "更新履歴は人間用"
    statement = "共有ナレッジの更新履歴（出どころ）は人間が見るもので、どのAI役割の文脈にも読み込まない。"
    scope = [ref.component("knowledge"), ref.component("knowledge_history")]
}

ael.Invariant("state_store_is_truth") {
    category = "consistency"
    title = "状態ストアが正本"
    statement = "決定事項・進捗・報告は必ず状態ストアへ記録する。役割の文脈は作業用の記憶であり、圧縮・破棄で事実が消えてはならない。"
    scope = [ref.component("engine")]
}

ael.Decision("verifier_corrects_drift_not_quality") {
    title = "検証者は方向のずれ是正、品質は作業ステップ側"
    statement = "検証者の役割は大きな作業方針のずれ（プロンプトインジェクション等による逸脱）の検知と軌道修正であり、品質チェックは作業ステップの中にプロセスとして含める。"
    rationale = "検証者に品質向上の提案をさせると、意見が全部作業化してリトライが上限まで回り、成果物が冗長化する悪循環が実機で観測された（2026-12-10）。"
    governs = [ref.component("verifier"), ref.component("planner"), ref.component("worker")]
    rejected_alternatives = {
        verifier_as_quality_gate = "検証者が小言の多い品質ゲートになり、要約ゴールでは情報を足す方向に働いて要約でなくなる。"
    }
}

ael.Decision("store_false_history") {
    title = "履歴はクライアント側で保持（store=false）"
    statement = "全役割のセッションは Responses API の store=false で運用し、履歴はサーバー側に任せずクライアント側で保持・圧縮する。"
    rationale = "文脈圧縮を自前で制御するため。代償として継続セッションでは履歴を毎回送るため入力トークンが増える。"
    governs = [ref.component("front_desk"), ref.component("planner"), ref.component("worker")]
    rejected_alternatives = {
        server_side_history = "previous_response_id によるサーバー管理では圧縮の制御ができない。"
    }
}

impl.Bind(ref.component("front_desk")) {
    owns = [impl.glob("src/front/**")]
    code = [impl.symbol("FrontDesk")]
}

impl.Bind(ref.component("engine")) {
    owns = [impl.glob("src/engine/**")]
    code = [impl.symbol("GoalCycleEngine")]
}

impl.Bind(ref.component("planner")) {
    owns = [impl.glob("src/planner/**")]
    code = [impl.symbol("Planner")]
}

impl.Bind(ref.component("worker")) {
    owns = [impl.glob("src/worker/**")]
    code = [impl.symbol("Worker")]
}

impl.Bind(ref.component("verifier")) {
    owns = [impl.glob("src/verifier/**")]
    code = [impl.symbol("Verifier")]
}

impl.Bind(ref.component("knowledge")) {
    owns = [impl.glob("src/knowledge/knowledgeStore.ts")]
    code = [impl.symbol("KnowledgeStore")]
}

impl.Bind(ref.component("knowledge_history")) {
    owns = [impl.glob("src/knowledge/history.ts")]
    code = [impl.symbol("KnowledgeHistory")]
}

impl.Bind(ref.component("cli_tools")) {
    owns = [impl.glob("src/tools/**")]
    code = [impl.symbol("CliRunner")]
}

impl.Bind(ref.invariant("verifier_independence")) {
    verified_by = [impl.symbol("verifier::judges_only_fixed_criteria")]
}

impl.Bind(ref.invariant("registered_cli_only")) {
    verified_by = [impl.symbol("cli_runner::rejects_unregistered_tool")]
}
