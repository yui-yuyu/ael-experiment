# ael-experiment

AEL（Agentic Engineering Language、https://ael.sh/ ）の実験用リポジトリ。Windows自律エージェントの設計記述への適用可否を、実物で検証した記録。

実験日: 2026-12-12 / AEL CLI v0.2.0（npm `@0xff-ai/ael`）/ Node v24

## 実験内容

設計文書 [windows-agent-docs](https://github.com/yui-yuyu/windows-agent-docs) の「役割構成」（02-roles.md）を題材に、窓口・プランナー・ワーカー・検証者・エンジン・共有ナレッジ・更新履歴・登録済みCLIツールを Component として、線引きを Invariant / Decision として `.ael/system.k` に記述した。コードはダミーの TypeScript サンプル（`src/`、`tests/`）で、`impl.Bind` による owns glob・symbol・verified_by の束縛を試した。

## 1. セットアップの手間と生成物

- `npm i -g @0xff-ai/ael`（数秒）→ `ael setup --yes` で完了。手間はほぼ無い
- 生成物: `.ael/kcl.mod`、`.ael/system.k`（スターター）、`.ael/.gitignore`、`.ael/.gen/`（スキーマ実体。gitignore 対象）、`.agents/skills/ael/SKILL.md`（エージェント用スキル）
- フックは setup では入らない（`ael hook install` が別途必要）。今回の環境では Git pre-commit の導入に失敗した（`/dev/null is not a directory` という環境依存のエラー）。想定外の権限要求やネットワーク送信は観測されなかった。check はオフラインで動く
- `ael doc authoring` 等のガイド・スキーマ参照が CLI 内蔵でオフラインで読める

## 2. 書いてみた感触（表現力）

書けたもの:

- 役割＝Component、依存の禁止＝`forbids`（理由付き）、不変条件＝Invariant（カテゴリ・scope・preserves）、設計判断＝Decision（rationale と `rejected_alternatives` が必須級）。「検証者は方向のずれ是正で品質チェックは作業ステップ側」「store=false」といった判断と却下理由は、散文より構造化されて残る
- 日本語の title / statement はそのまま使え、エラーや生成Markdownにも日本語で出る
- 書く過程で check が「scope はあるが preserves する主体が無い」「security カテゴリの Invariant に verifier が無い」と指摘し、設計の穴を埋めさせられた。これは良い体験

書けない／検査されないもの:

- 時間的・振る舞いの規則（介入の反映タイミング、リトライ上限、圧縮閾値、配布タグの細部）は statement や Operation の pre/post に散文で書くしかなく、機械検査の対象外（公式ガイドも「pre/post/statement は散文、レビューで確認」と明記）
- **C# が対応言語に無い**（対応は Rust / C / TypeScript・JS / Go / Python）。実験で `.cs` ファイルを追加しても check は完全に無視した（未所有エラーも出ない）。実物は .NET / C# なので、symbol 束縛・import 検査・カバレッジといった中核機能がそのままでは効かない。glob による所有宣言だけは言語非依存で書けるが、検査の実効性は大きく落ちる

## 3. check の効き（ずれ検知の実例）

意図的に作ったずれと結果:

| ずれ | 結果 |
|------|------|
| 検証者がワーカーを import（禁止依存） | `arch/forbidden-dep` エラー。禁止理由（日本語）がそのまま引用される |
| 束縛シンボルのリネーム | `bind/broken-anchor` エラー。関連する Decision と却下済み代替案までエラーに表示される |
| 束縛ファイルの移動 | `bind/broken-anchor` エラー＋ lock との差分警告（移動先まで特定） |
| メソッドのシグネチャ変更 | **検知されず**（アンカーがクラス単位のため。lock の署名もクラス単位） |
| C# ファイルの追加 | **完全に無視**（対応言語外） |

エラーメッセージの質は高い。ルール名、場所、理由、直し方（fix_in_code）、エスカレーション条件、参照ドキュメントまで付く。`ael lock` で束縛の署名・verifier を固定し、差分をレビュー対象にできる。

## 4. 人の読みやすさ

- `ael map` がシステムマップを Markdown 表で生成する（[docs/system-map.generated.md](docs/system-map.generated.md)）。`ael contract <file>` はファイル単位の編集契約を Markdown で出す（[docs/contract-verifier.generated.md](docs/contract-verifier.generated.md)）。どちらもそのまま MkDocs 等に載せられる形
- `ael serve` の Workbench はローカルサーバー（既定 127.0.0.1:5273）で動く SPA で、埋め込みアセット＋ `/api/w/<workspace>/...` の API 構成。起動と HTTP 応答は確認したが、この環境にはブラウザが無く画面のスクリーンショットは撮れなかった。静的HTMLとして書き出すコマンドは見当たらず、GitHub Pages のような静的公開にはそのまま使えない（サーバー常駐か、Markdown 生成物を載せる形になる）

## 5. 置き場所の考察

- AEL の束縛（owns glob、symbol、verifier）はリポジトリ相対パス前提で、**コードと同一リポジトリ内が前提**の設計。doc リポジトリを分離した現行構成では、設計側からコードへの束縛が張れず、検査の主戦場が消える
- 導入するなら `.ael/` はコード側リポジトリに置き、doc リポジトリは散文の設計文書と生成Markdown（map / contract）の掲載先、という二層が現実的。CI（GitHub Actions）で `ael check` を回す形なら Node はランナー標準で、手元環境への影響は無い
- ただし C# 未対応が解消されない限り、コード側に置いても検査は「所有 glob と散文の整合」程度に留まる

## 結論としての推奨

**現時点では見送り（部分採用の余地あり）。**

- 理由: 最大の障壁は C# 未対応。うちの実コードに対して中核の検査（依存禁止、シンボル束縛、verifier）が効かず、導入コストに見合う保証が得られない
- 部分採用の余地: Decision / Invariant の書き方（却下理由を必ず残す、scope と preserves を明示する）は、現行の Markdown 設計文書にも取り入れる価値がある。`ael map` 相当の表は手書きでも維持できる
- 再検討の条件: AEL が C# に対応したとき。その場合はコード側リポジトリに `.ael/` を置き、CI で check、doc サイトには生成Markdownを載せる形が第一候補
