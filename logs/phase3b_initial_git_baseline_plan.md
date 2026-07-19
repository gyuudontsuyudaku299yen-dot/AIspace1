# Phase 3B 初回Gitベースライン・バックアップ対象 実行前設計

## 状態

- 実行日: 2026-07-19
- 作業ルート: `C:\AI_Control`
- 状態: 設計完了、実行前停止
- Git初回commit、Git add、バックアップ作成、`.gitignore`変更は未実施

## 開始前Safety Check

| 確認項目 | 結果 |
|---|---|
| 現在地 | `C:\AI_Control` |
| 優先規則 | ルート`AGENTS.md`、`docs\standard_development_workflow.md`、`docs\approval_boundaries.md`を確認 |
| 基本文書 | `README.md`と`logs\phase3a_workflow_design.md`を確認 |
| Gitブランチ | `main` |
| Gitコミット数 | 0。初回コミット前 |
| Git状態 | 既存項目はすべて未追跡 |
| `.gitignore` | 存在し、内容を確認 |
| `backup` | 存在。内容は`.gitkeep`のみ |
| `workspace` | uvキャッシュ、一時領域、取得済みinstaller、archiveが存在 |
| `tools` | workspace-local uv 0.11.29の実行ファイル3件が存在 |
| `projects` | `uv_python_smoke_test`、`.venv`、キャッシュ、`uv.lock`が存在 |
| `logs`、`docs` | Phaseログと標準文書が存在 |
| `templates`、`prompts` | Pythonテンプレートと空ディレクトリ保持用`.gitkeep`が存在 |
| 本ログ | 開始時は未存在 |

同名ログまたは調査停止を要する想定外状態は検出しなかった。

## A. 初回Git管理に含める候補

次のファイルを初回ベースラインへ含める。

```text
C:\AI_Control\.gitignore
C:\AI_Control\AGENTS.md
C:\AI_Control\README.md
C:\AI_Control\backup\.gitkeep
C:\AI_Control\docs\approval_boundaries.md
C:\AI_Control\docs\standard_development_workflow.md
C:\AI_Control\logs\.gitkeep
C:\AI_Control\logs\phase2_installation_plan.md
C:\AI_Control\logs\phase2_installation_result.md
C:\AI_Control\logs\phase3a_workflow_design.md
C:\AI_Control\logs\phase3b_initial_git_baseline_plan.md
C:\AI_Control\logs\setup_baseline.md
C:\AI_Control\projects\.gitkeep
C:\AI_Control\projects\uv_python_smoke_test\.gitignore
C:\AI_Control\projects\uv_python_smoke_test\README.md
C:\AI_Control\projects\uv_python_smoke_test\pyproject.toml
C:\AI_Control\projects\uv_python_smoke_test\src\uv_python_smoke_test\__init__.py
C:\AI_Control\projects\uv_python_smoke_test\src\uv_python_smoke_test\calculator.py
C:\AI_Control\projects\uv_python_smoke_test\tests\test_calculator.py
C:\AI_Control\projects\uv_python_smoke_test\uv.lock
C:\AI_Control\prompts\.gitkeep
C:\AI_Control\templates\.gitkeep
C:\AI_Control\templates\python_project_template\.gitignore
C:\AI_Control\templates\python_project_template\AGENTS.md
C:\AI_Control\templates\python_project_template\README.md
C:\AI_Control\templates\python_project_template\data\processed\.gitkeep
C:\AI_Control\templates\python_project_template\data\raw\.gitkeep
C:\AI_Control\templates\python_project_template\docs\.gitkeep
C:\AI_Control\templates\python_project_template\pyproject.toml
C:\AI_Control\templates\python_project_template\reports\.gitkeep
C:\AI_Control\templates\python_project_template\scripts\.gitkeep
C:\AI_Control\templates\python_project_template\src\.gitkeep
C:\AI_Control\templates\python_project_template\tests\.gitkeep
C:\AI_Control\workspace\.gitkeep
```

Phase 3Bログ作成前の集計では、実行バイナリとworkspace生成物を除いた管理候補は33ファイル、約78,764 bytesだった。本ログを加えた最終サイズはcommit直前に再集計する。

## B. Git管理から除外する候補

次をGit管理から除外する。

- `.git`内部
- すべての`.venv`
- `.pytest_cache`、`__pycache__`、`*.pyc`、mypy・ruff・coverageキャッシュ
- `C:\AI_Control\workspace\uv-cache`全体
- `C:\AI_Control\workspace\uv-temp`全体
- `C:\AI_Control\workspace\uv-project-temp`全体
- `C:\AI_Control\workspace\uv_install.ps1`
- `C:\AI_Control\tools\uv\uv.exe`
- `C:\AI_Control\tools\uv\uvx.exe`
- `C:\AI_Control\tools\uv\uvw.exe`
- installer、ダウンロード済みarchive、lock形式の一時ファイル
- ビルド生成物、実行時生成物、ログ拡張子`.log`、一時ファイル
- `.env`、認証ファイル、秘密鍵、秘密情報
- OS・エディター固有ファイル
- バックアップ実体。ただし`backup\.gitkeep`は含める
- 将来追加される大容量データ、モデル、DB。ファイル形式だけに依存せず追加時に個別判定する

## C. 個別判断対象

| パス | 種類・サイズ | 用途 | 再取得可能性 | Git管理の利点 | Git管理の欠点 | 推奨判断と理由 |
|---|---:|---|---|---|---|---|
| `C:\AI_Control\tools\uv\uv.exe` | Windows実行ファイル、76,024,832 bytes | uv本体 | 承認済み外部通信により同版を再取得できる可能性あり。将来の配布継続は保証されない | オフラインでclone直後に利用可能 | Git履歴を約72.5 MiB増加させ、差分レビュー不能 | Git除外。初回commit前バックアップには含め、版とハッシュを記録する |
| `C:\AI_Control\tools\uv\uvx.exe` | Windows実行ファイル、339,456 bytes | uv tool実行補助 | uv配布物から再取得可能 | オフライン利用 | バイナリでレビュー不能 | Git除外。uv本体と同じバックアップ単位に含める |
| `C:\AI_Control\tools\uv\uvw.exe` | Windows実行ファイル、339,456 bytes | Windows GUIサブシステム版uv | uv配布物から再取得可能 | オフライン利用 | バイナリでレビュー不能 | Git除外。uv本体と同じバックアップ単位に含める |
| `C:\AI_Control\workspace\uv_install.ps1` | PowerShell installer、22,658 bytes | uv取得時に使用した配布スクリプト | 承認済み外部通信で再取得可能 | 導入経緯の再現に役立つ | workspaceの一時取得物で、実行すると通信・PATH変更の可能性がある | Git除外。監査用に初回バックアップへ含める |
| `C:\AI_Control\workspace\uv-temp` | ディレクトリ、25,534,683 bytes、1ファイル | ダウンロード済み`uv.zip` | 配布元から再取得可能 | オフライン再展開が可能 | tools内実体と重複し、大容量archive | Git・バックアップとも除外。現在は削除せず残置 |
| `C:\AI_Control\workspace\uv-cache` | ディレクトリ、7,608,407 bytes、704ファイル | uv依存キャッシュ | lockと外部取得により再生成可能 | オフライン同期に有利 | 多数の生成物で履歴を汚染 | Git・通常バックアップとも除外。現在は削除せず残置 |
| `C:\AI_Control\workspace\uv-project-temp` | ディレクトリ、0-byteファイル1件 | uv一時ロック | 再生成可能 | 利点なし | 実行時生成物 | Git・バックアップとも除外。現在は削除せず残置 |
| `C:\AI_Control\backup\.gitkeep` | テキスト、1 byte | 空ディレクトリ保持 | 容易に再作成可能 | clone後もbackup構造を保持 | 実質的な欠点なし | Git管理する。バックアップ実体は除外する |
| `C:\AI_Control\projects\uv_python_smoke_test\uv.lock` | TOML形式lock、4,641 bytes | 解決済み依存関係の固定 | 外部再解決可能だが同一結果は保証されない | 再現性と監査性を確保 | 更新時に差分が生じる | Git管理する |
| `C:\AI_Control\logs`のPhaseログ | Markdown 5件、調査時合計42,868 bytes | 判断・導入・検証履歴 | 人手の記録で再取得不能 | 監査性と再現性 | 環境固有情報を含み得る | Git管理する。ただしremote push前に個人情報を再確認する |
| 将来のデータ・モデル・DB | サイズ未確定 | 入出力データ、学習物、状態 | 対象ごとに異なる | 小さなfixtureなら再現性向上 | 大容量、秘密情報、ライセンス、履歴肥大化 | 既定はGit除外。小型の匿名fixtureだけを個別承認後に管理する |

## 秘密情報・不要ファイル検査結果

- Git候補のテキストファイルを対象に、秘密鍵ヘッダー、資格情報代入、Cookie代入、Bearerトークンのパターンを値を出力しない方法で検査した。
- 秘密情報パターン検出数: 0
- `.env`、credentials、secrets、Cookie、秘密鍵を示す疑わしいファイル名: 0
- 大容量候補: `tools\uv\uv.exe`と`workspace\uv-temp`内の`uv.zip`
- `logs\phase2_installation_plan.md`と`logs\phase2_installation_result.md`にユーザープロファイルを示す絶対パス表記がある。認証情報ではないが、remote push前の個人情報レビュー対象とする。
- `.venv`、Pythonキャッシュ、uvキャッシュ、一時領域をGit管理候補から除外する。

秘密情報らしい値は検出されなかったため、値の表示および記録は行っていない。

## `.gitignore`評価

| 確認項目 | 判定 |
|---|---|
| `.venv` | 除外済み |
| Pythonキャッシュ、`.pyc` | 除外済み |
| pytestキャッシュ | 除外済み |
| uvキャッシュ | `workspace\uv-cache`内の独自`.gitignore`で現在は除外されるが、ルート方針として不足 |
| `workspace\uv-temp` | 除外されていない。不足 |
| `workspace\uv-project-temp` | 除外されていない。不足 |
| `workspace\uv_install.ps1` | 除外されていない。不足 |
| backup実体 | `backup/*`で除外済み、`.gitkeep`のみ再許可 |
| Markdown Phaseログ | 除外されず、Git管理方針と整合 |
| `uv.lock` | 除外されていない。正しい |
| ソース、テスト、Markdown、設定 | 誤った包括除外なし |
| workspace-local uv実行ファイル | 除外されていない。今回の推奨方針に対して不足 |

初回commit前に`.gitignore`変更が必要である。今回は変更しない。提案差分は次のとおり。

```diff
 # Keep workspace structure
+workspace/*
 !backup/
 !backup/.gitkeep
 !logs/
 !logs/.gitkeep
 !projects/
 !projects/.gitkeep
 !prompts/
 !prompts/.gitkeep
 !templates/
 !templates/.gitkeep
 !workspace/
 !workspace/.gitkeep
+
+# Workspace-local tool binaries are restored from an approved backup or download
+tools/uv/*.exe
```

`workspace/*`を先に除外し、既存の`!workspace/`と`!workspace/.gitkeep`で構造だけを再許可する。これによりinstaller、archive、cache、一時ロックを一括除外する。

## バックアップ計画

### 判定

初回commit実行前のバックアップは必要である。現在はGitコミットが0件で、人間が作成した文書、設定、ログ、ソースをGitから復元できない。

### 対象

- Git管理推奨ファイル一式
- `C:\AI_Control\tools\uv`の実行ファイル3件
- `C:\AI_Control\workspace\uv_install.ps1`

### 除外対象

- `.git`、`backup`実体
- `.venv`、`.pytest_cache`、`__pycache__`、`*.pyc`
- `workspace\uv-cache`、`workspace\uv-temp`、`workspace\uv-project-temp`
- その他キャッシュ、一時ファイル、ビルド生成物

### 保存先候補

`C:\AI_Control\backup\ai_control_pre_initial_commit_YYYYMMDD_HHMMSS`

実行時にPowerShellの`Get-Date -Format 'yyyyMMdd_HHmmss'`で時刻部分を確定する。保存先が既に存在した場合はコピーせず停止する。

### 想定サイズ

調査時の対象は36ファイル、76,805,165 bytes、約73.2 MiBである。Phase 3Bログと承認後の`.gitignore`変更により数十KiB増加するため、実行直前に再集計する。

### コピー方法

承認後、`robocopy`を使用し、コピー元を`C:\AI_Control`、コピー先を上記timestampディレクトリとする。`.git`、`backup`、仮想環境、キャッシュ、一時領域を`/XD`で、`.pyc`等を`/XF`で明示的に除外する。実行前に確定した完全なコマンドを再提示する。

### 整合性確認方法

1. コピー元とコピー先の相対パス一覧を比較する。
2. 対象ファイル数と合計bytesを比較する。
3. 各対象ファイルのSHA-256を計算し、相対パスごとに一致を確認する。
4. 除外対象がコピー先にないことを確認する。

### 復元方法

復元は別の承認区分Cとして扱う。復元前に現在状態を退避し、バックアップと復元先の差分を提示する。承認後、対象ファイルを個別指定して`C:\AI_Control`へコピーし、SHA-256、Git状態、文書・ソースの静的検証を行う。既存ファイルへの一括上書きは行わない。

### 影響と未作成時のリスク

- 作成の影響: `backup`内へ約73.2 MiBの新規コピーを作成し、ディスクを消費する。バックアップ実体は`.gitignore`によりGit対象外となる。
- 作成しない場合: 初回commit前のファイル損失、誤編集、誤削除からGitで復元できず、Phaseログや設計文書を再現できない。

## Git初回commit計画

### 前提

1. バックアップ作成と整合性確認を先に完了する。
2. 承認済み差分で`.gitignore`を変更する。
3. 秘密情報検査を再実行する。
4. Git管理候補一覧が本計画と一致することを確認する。

### git addの方法

`git add .`は使用しない。管理対象を明示して次のように追加する。

```powershell
git add -- .gitignore AGENTS.md README.md
git add -- backup/.gitkeep docs logs prompts/.gitkeep
git add -- templates projects/.gitkeep projects/uv_python_smoke_test
git add -- workspace/.gitkeep
```

各コマンドの直後に`git status --short`を確認する。`tools`とworkspace生成物は追加しない。

### staged差分確認

```powershell
git status --short --branch
git diff --cached --name-status
git diff --cached --stat
git diff --cached --check
git diff --cached -- . ':(exclude)*.lock'
git diff --cached -- projects/uv_python_smoke_test/uv.lock
```

ファイル名一覧を本計画と照合し、想定外のstaged項目が1件でもあればcommitせず停止する。

### 秘密情報の最終確認

- stagedされたテキストだけを対象に、秘密鍵、password、API key、token、Cookie、認証ファイル名、個人パスを再検査する。
- 検査結果は値を表示せず、ファイル名と検出種別だけを報告する。
- 秘密情報らしい内容があればcommitせず停止する。
- Phase 2ログのユーザープロファイル絶対パスは、local commitへの収録可否を実行承認に含める。将来のremote push前には再判断する。

### commitメッセージ案

```text
chore: establish AI_Control development baseline
```

### commit予定コマンド

```powershell
git commit -m "chore: establish AI_Control development baseline"
```

### commit後の確認

```powershell
git status --short --branch
git log -1 --oneline --decorate
git show --stat --summary HEAD
git ls-tree -r --name-only HEAD
```

コミット数が1、branchが`main`、作業ツリーに想定外の変更がないこと、除外対象がcommitに含まれないことを確認する。pushは行わない。

### rollback方針

- commit前: 想定外のstagingがあればcommitせず停止する。index解除はGit変更に当たるため、対象コマンドを提示して追加承認を得る。
- commit後: 初回コミットを履歴から消す`reset`や参照削除は使用しない。誤りは原則として追加の修正commitで訂正する。
- ファイル破損時: 承認済みバックアップから対象ファイルだけを復元し、検証後に別commitを提案する。
- rollback、restore、revert、reset、checkoutによる破棄、バックアップ復元はいずれも別の実行直前承認を必要とする。

### commitを実施しない場合の影響

- Gitによる復元基点が引き続き存在しない。
- 差分管理、branch運用、履歴監査を安全に開始できない。
- 未追跡ファイルの誤削除や上書きに対してGit rollbackが使えない。

## 実行予定コマンド

承認後は次の順で実行する。各段階の完全なコマンドと確定timestampは実行直前に再提示する。

1. `git status`、コミット数、対象一覧、サイズの再確認
2. timestamp付きバックアップディレクトリの新規作成
3. `robocopy`による除外指定付きコピー
4. 相対パス、bytes、SHA-256によるバックアップ整合性確認
5. 承認済み差分による`.gitignore`変更
6. `git check-ignore`と`git status --ignored`による除外確認
7. 値を表示しない秘密情報再検査
8. 明示パス方式の`git add`
9. staged一覧、差分、whitespace、秘密情報の最終確認
10. `git commit -m "chore: establish AI_Control development baseline"`
11. commit後検証。branch、merge、pushは実行しない

## 変更範囲

実行承認後に予定される変更は次に限定する。

- `C:\AI_Control\backup\ai_control_pre_initial_commit_<timestamp>`の新規作成
- `C:\AI_Control\.gitignore`への提示済み除外規則追加
- Git indexへの明示対象の追加
- `main`への初回commit 1件

既存ソース、文書、テンプレート、Python、uv、`.venv`、Windows設定は変更しない。

## 想定される影響

- backup内に約73.2 MiB以上のディスク使用が増える。
- `.gitignore`によりworkspace生成物とuv実行バイナリがGit候補から除外される。
- 初回commit後は管理対象に復元基点ができる。
- `tools\uv`はGit cloneだけでは復元されず、承認済みバックアップまたは将来の承認済みダウンロードが必要になる。
- 外部通信、管理者権限、PATH・環境・Windows設定変更は不要。

## 実行しない場合の影響

- 初回GitベースラインとGit rollback基点が作られない。
- 現在のworkspace-local uv実体と人手成果物に統一された保全点がない。
- Phase 3C以降で変更を重ねるほど、初回ベースラインの対象判定が難しくなる。

## 実行直前に必要な承認項目

次の4操作を個別に承認する必要がある。

1. timestamp付きバックアップの新規作成と約73.2 MiBのコピー
2. `C:\AI_Control\.gitignore`への提示差分の追記
3. 明示したファイルに限定した`git add`
4. `main`への初回commit 1件

承認要求時は、操作内容、対象、目的、完全なコマンド、変更範囲、影響、外部通信先「なし」、管理者権限「不要」、rollback方法、実行しない場合の影響を再提示する。Phase 2ログのユーザープロファイル絶対パスをlocal commitへ含める判断も確認する。

## 次の推奨手順

1. 人間が本計画と個別判断を確認する。
2. Phase 2ログの環境固有絶対パスをlocal commitへ含めるか決定する。
3. 上記4操作について実行直前承認を行う。
4. 承認された場合だけ、バックアップ、`.gitignore`変更、明示的staging、初回commitを順番に実施する。
5. Phase 3C以降は初回commitの検証完了後、別の明示指示で開始する。

現時点ではバックアップ、`.gitignore`変更、git add、commit、branch、merge、push、削除、外部通信、インストール、更新を実行せず停止する。
