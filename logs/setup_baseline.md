# 開発環境ベースライン

## 実行情報

- 実行日時: 2026-07-17 15:18:27 +09:00
- 作業場所: `C:\AI_Control`
- 段階: AI開発環境構築 第1段階

## 確認できた開発ツール

| ツール | バージョン |
|---|---|
| git | 2.55.0.windows.3 |
| node | v24.18.0 |
| npm | 11.16.0 |
| codex | codex-cli 0.144.5 |
| code | 1.129.0 (x64) |
| wsl | 2.7.10.0（出力の一部は文字化けしたが版番号は確認） |

## 未導入または確認できなかったツール

| ツール | 状態 |
|---|---|
| python | 確認不可（コマンドは検出されたが版番号を取得できず） |
| py | 未導入 |
| pip | 未導入 |
| uv | 未導入 |

## 作成または変更したファイル

- ルート `.gitignore`
- ルート `README.md`
- `logs/setup_baseline.md`
- `backup/.gitkeep`、`logs/.gitkeep`、`projects/.gitkeep`、`prompts/.gitkeep`、`templates/.gitkeep`、`workspace/.gitkeep`
- `templates/python_project_template/` 配下の指定された雛形一式
- Git初期化により `.git/` を構成

## 実行したコマンド

- `$pwd.Path`
- `Get-ChildItem -Force`
- `Get-Content -Raw -LiteralPath .\AGENTS.md`
- `Test-Path` による対象ファイル、バックアップの確認
- `git rev-parse --is-inside-work-tree`
- `git status --short --branch`
- `Get-Command` と各コマンドの `--version`
- `Get-ChildItem -Force -LiteralPath .git`
- `git init -b main`
- `New-Item -ItemType Directory` による指定テンプレートフォルダの作成
- `Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz'`
- 最終検証用のファイル構成確認、`git branch --show-current`、`git status`

## Gitの状態

- 開始時: `.git` フォルダは存在したが、有効なGitリポジトリではなかった
- 対応: `git init -b main` で初期化
- ブランチ: `main`
- コミット: 実施していない
- 最終状態: 本ファイル末尾の検証時点で、新規ファイルは未追跡

## 今後必要と考えられる環境構築項目

- 正式なPython実行環境の導入とバージョン確認
- `uv` の導入
- Pythonプロジェクトごとの仮想環境作成
- `pytest` など開発依存関係の導入
- 必要に応じたWSL環境の動作確認

これらは次段階で内容を確認し、人間の事前承認を得てから実施します。

## 非実施事項

外部サイトへのアクセス、ソフトのダウンロード、パッケージのインストール、Windows設定変更、環境変数変更、管理者権限が必要な操作は実施していません。認証情報や秘密情報も保存していません。
