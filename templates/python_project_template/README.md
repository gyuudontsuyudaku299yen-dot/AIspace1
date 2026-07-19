# {{PROJECT_TITLE}}

## プロジェクト概要

`{{PROJECT_NAME}}`は`C:\AI_Control`標準のPythonプロジェクトです。Python 3.12以上、uv、srcレイアウトを使用します。

## 動作環境

- Windows PowerShell
- Python 3.12以上
- `C:\AI_Control\tools\uv\uv.exe`

## セットアップ

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

## 実行方法

```powershell
.\.venv\Scripts\python.exe -m {{PACKAGE_NAME}}
```

## テスト方法

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\test.ps1
```

## 品質チェック

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\check.ps1
```

ruff check、ruff format --check、mypy、pytestを順番に実行します。

## ディレクトリ構成

- `src/{{PACKAGE_NAME}}`: アプリケーションコード
- `tests`: 自動テスト
- `config/default.toml`: 標準設定
- `docs`: 設計、開発、運用文書
- `scripts`: Windows PowerShell運用スクリプト
- `data/input`、`data/output`、`data/temp`: Git管理外データ
- `logs`: rotation対象ログ
- `reports`: テスト・分析レポート

## 設定方法

標準設定は`config/default.toml`です。相対パスはプロジェクトルート基準で解決します。秘密情報は環境変数で渡し、`.env`をcommitしません。`.env.example`には値ではなく変数名と説明だけを記載します。

## logging

コンソールと`logs/application.log`へUTF-8で出力し、ファイルはrotationします。秘密情報、認証情報、パスワード、APIキー、トークンをログへ渡してはいけません。

## Git運用

`-InitGit`付きで生成した場合、`core.hooksPath=hooks`がローカルリポジトリ設定に登録される。pre-commitは秘密情報と`.env`を拒否し、pre-pushはremote `backup`の`backup`ブランチとタグ以外を拒否する。誤検知は`hooks/secret-scan-allowlist.txt`へリポジトリ相対パスを1行ずつ追加し、別途レビューする。`--no-verify`による回避は追加承認なしに行わない。

Phase成果物は差分とテストを確認してローカルcommitします。push、remote変更、merge、rebase、reset、force、amend、履歴改変は追加承認なしに行いません。

## 禁止事項

- 作業対象外への書き込み
- 秘密情報や`.env`のcommit
- テストを省略した完了扱い
- ユーザー作成データ、ログ、レポート、設定、backupの無断削除
- 管理者権限の使用

## トラブルシューティング

- uvが見つからない: プロジェクトが`C:\AI_Control`配下にあり、`C:\AI_Control\tools\uv\uv.exe`が存在するか確認します。
- ExecutionPolicyで失敗する: `powershell -ExecutionPolicy Bypass -File <script>`をプロセス限定で使用します。永続設定は変更しません。
- 設定読込に失敗する: `config/default.toml`の`[app]`と必須キーを確認します。

## Codex運用ルール

ルートと本プロジェクトの`AGENTS.md`を優先します。承認済みPhase内ではSafety Checkからローカルcommitまで連続実行し、外部・破壊的・権限変更操作だけを停止対象とします。
