# AI開発環境構築 Phase 2 インストール計画

## 実行情報

- 計画作成日時: 2026-07-17 20:40:20 +09:00
- 作業ルート: `C:\AI_Control`
- 承認前の変更範囲: 本計画書の新規作成のみ
- 外部通信、ダウンロード、インストール、Windows設定変更、環境変数変更、管理者権限、Gitコミット: 未実施

## Safety Check

| 確認項目 | 結果 |
|---|---|
| 現在地 | `C:\AI_Control`、適合 |
| ルートの `AGENTS.md` | 存在し、内容を確認済み |
| `.gitignore` | 存在 |
| `README.md` | 存在 |
| `logs\setup_baseline.md` | 存在 |
| `templates\python_project_template` | ディレクトリとして存在 |
| Gitブランチ | `main`（まだコミットなし） |
| Git状態 | ルート配下が未追跡。既存変更には触れない |
| `backup` | ディレクトリとして存在 |
| 今回の作業範囲 | 診断と本計画書の新規作成まで |

Safety Check の必須条件は満たしている。

## 現在の環境

### Windows側

| 項目 | 検出結果 |
|---|---|
| エディション | レジストリ表示 `Windows 10 Pro`。ただし DisplayVersion `25H2`、Build `26200.8875` であり、製品名表示は互換性上の旧表記である可能性が高い |
| CPU/OSアーキテクチャ | x64 |
| PowerShell | 7.6.3 |
| Cドライブ空き | 186,811,265,024 bytes（約174 GiB） |
| winget | 実体は検出。ただし `--version` が値を返さず、利用可否はインストール前に再検証が必要 |
| Git | 2.55.0.windows.3 |
| Node.js | v24.18.0 |
| npm | 11.16.0 |
| Codex | コマンドは検出したが、読み取り専用制約下でユーザープロファイル内DBを開けず版番号取得失敗。書き込みは拒否された |
| VS Code | 1.129.0, x64 |
| WSL | `wsl.exe` は検出。ただしサービスアクセスが `E_ACCESSDENIED` で失敗 |

### Python関連

| コマンド | 検出結果 | 判定 |
|---|---|---|
| `python` | `C:\Users\isozaki\AppData\Local\Microsoft\WindowsApps\python.exe` | Microsoft Store実行エイリアスのみ。正式導入済みとは判定しない |
| `python3` | `C:\Users\isozaki\AppData\Local\Microsoft\WindowsApps\python3.exe` | Microsoft Store実行エイリアスのみ。正式導入済みとは判定しない |
| `py` | 未検出 | Python Launcherなし |
| `pip` | 未検出 | 利用不可 |
| `pip3` | 未検出 | 利用不可 |
| `uv` | 未検出 | 利用不可 |

`where.exe` でも `python` と `python3` は WindowsApps の実行エイリアスだけで、`py`、`pip`、`pip3`、`uv` は見つからなかった。

### WSL側

- `wsl.exe` 自体は存在する。
- ディストリビューション一覧は WSL サービスの `E_ACCESSDENIED` で取得できなかった。
- そのため Ubuntu、Python、pip、Git の各バージョンは未確認であり、推測しない。
- WSL内へのインストールや更新は行っていない。
- 必要なら別途、読み取り専用WSL診断について権限・実行条件を確認して承認を得る。

## Windows側とWSL側の違い

- Windows側は Git、Node.js、npm、VS Code を直接確認でき、主開発環境として利用可能。
- Windows側に正式なPython、Launcher、pip、uvはまだ確認できない。
- WSL側はサービスアクセス拒否により現状不明。今回の標準環境の前提には含めず、Linux固有の検証、シェル、コンテナ等が必要な場合だけ補助利用する。

## 推奨する標準構成

- Windows x64 を主環境とする。
- Pythonは **CPython 3.13 x64** を推奨する。2026年時点の新しさと主要ライブラリ互換性のバランスを優先した保守的な標準とし、導入直前に利用可能なパッケージ版を外部通信なしで確認できない場合は、承認範囲を広げず停止する。
- ユーザー単位の公式CPythonを `winget` で導入し、Python Launcher (`py`) と `pip` を含める。
- `uv` は Astral公式の winget パッケージをユーザー単位で導入する。
- 新規プロジェクトは `C:\AI_Control\projects` 配下に作成し、`C:\AI_Control\templates\python_project_template` を基にする。
- 各プロジェクトに `.venv` を作り、依存関係と `pytest` はプロジェクト単位で管理する。
- グローバルPythonへ開発ライブラリを大量導入しない。
- 認証情報は環境固有の安全な仕組みで扱い、リポジトリや平文ファイルへ保存しない。
- WSLはLinux固有用途だけに限定し、今回更新・導入しない。

## インストール予定と目的

### 1. CPython 3.13 x64（Python Launcher、pipを含む）

- 目的: Python開発、データ分析、確率計算、アプリ開発の標準ランタイムを用意する。
- 推奨方法: winget の `Python.Python.3.13` をユーザー単位で導入。
- 予定コマンド:

```powershell
winget install --id Python.Python.3.13 --exact --scope user --accept-package-agreements --accept-source-agreements
```

- 外部通信: あり。wingetソース照会とインストーラー取得。
- PATH変更: インストーラーがユーザーPATHへPython関連パスを追加する可能性あり。実行前承認対象。
- 管理者権限: `--scope user` を指定し、原則不要。要求された場合は停止する。
- Python Launcher: インストール後に `py --version` と `py -0p` で確認。含まれない場合は追加操作を自動実行せず再計画する。

### 2. uv

- 目的: 高速な仮想環境作成、Python/依存関係管理、再現可能なプロジェクト運用。
- 推奨方法: winget の Astral公式パッケージをユーザー単位で導入。
- 予定コマンド:

```powershell
winget install --id astral-sh.uv --exact --scope user --accept-package-agreements --accept-source-agreements
```

- 外部通信: あり。wingetソース照会とパッケージ取得。
- PATH変更: uvを直接起動できるようユーザーPATHが変更される可能性あり。実行前承認対象。
- 管理者権限: 原則不要。要求された場合は停止する。

### 3. 承認後のテスト用プロジェクトとpytest

- 目的: 仮想環境分離、パッケージ導入、Python実行、テスト成功、VS Code認識を実証する。
- 作成先候補: `C:\AI_Control\projects\phase2_environment_test`
- 予定コマンド（テンプレート内容を確認後、既存物を上書きしない形に確定）:

```powershell
uv venv C:\AI_Control\projects\phase2_environment_test\.venv --python 3.13
uv pip install --python C:\AI_Control\projects\phase2_environment_test\.venv\Scripts\python.exe pytest
C:\AI_Control\projects\phase2_environment_test\.venv\Scripts\python.exe -m pytest
```

- 外部通信: `pytest` と依存パッケージ取得時にあり。
- PATH変更: なし。仮想環境の実体パスを明示して実行する。
- 管理者権限: 不要。
- この操作はPython/uv導入とは分けて承認を求める。

## VS Code連携

- VS Code本体は利用可能。
- プロジェクトをフォルダ単位で開き、Pythonインタープリターとして `<project>\.venv\Scripts\python.exe` を選ぶ。
- Python拡張機能の有無は未確認。未導入の場合、拡張機能の外部取得は別途承認を得る。
- `.vscode` 設定を作成する場合も、対象プロジェクトと内容を提示してから行う。

## Codexが今後利用する標準コマンド

```powershell
py -3.13 --version
uv venv .venv --python 3.13
uv pip install --python .venv\Scripts\python.exe <package>
.venv\Scripts\python.exe <script.py>
.venv\Scripts\python.exe -m pytest
uv pip freeze --python .venv\Scripts\python.exe
```

PATH反映前や曖昧性がある場合は、検出した実体の絶対パスを使う。`pip` 単独より `python -m pip` または `uv pip --python ...` を優先する。

## インストール後の検証

```powershell
python --version
py --version
py -0p
py -3.13 -m pip --version
uv --version
where.exe python
where.exe py
where.exe pip
where.exe uv
C:\AI_Control\projects\phase2_environment_test\.venv\Scripts\python.exe --version
C:\AI_Control\projects\phase2_environment_test\.venv\Scripts\python.exe -m pytest --version
C:\AI_Control\projects\phase2_environment_test\.venv\Scripts\python.exe -m pytest
code.cmd --version
git status --short --branch
```

併せて、作成・変更先が `C:\AI_Control` 内だけであること、認証情報を保存していないこと、未承認のWindows設定・環境変数変更がないことを確認する。

## ロールバック方法

- Python: 導入した正確なパッケージIDを確認後、承認を得て `winget uninstall --id Python.Python.3.13 --exact` を実行する。
- uv: 承認を得て `winget uninstall --id astral-sh.uv --exact` を実行する。
- PATH: インストーラーによる変更内容を記録し、アンインストール後も残る場合は、内容を提示して別途承認を得て復元する。
- テスト用プロジェクト: 削除は必ず別途承認を得る。承認がなければ残置する。
- ロールバック操作自体も削除・環境変更・外部影響を伴うため、自動実行しない。

## 想定リスク

- wingetが検出されても正常動作しない可能性がある。
- パッケージID、利用可能バージョン、配布内容が更新されている可能性がある。
- PythonインストーラーがユーザーPATHを変更する可能性がある。
- WindowsAppsのPython実行エイリアスが正式Pythonより先に解決される可能性がある。エイリアス設定変更は別承認なしに行わない。
- Python Launcherが選択パッケージに含まれない、または別版になる可能性がある。
- uv/pytest取得は外部通信と第三者配布物の実行を伴う。
- WSL状態が未確認のため、WSLとの競合や連携について断定できない。
- VS Code Python拡張が未導入の場合、別途ダウンロードが必要。
- 現在のGitリポジトリは初回コミット前で全体が未追跡。Git操作で既存内容を巻き込まないよう注意する。

## 人間が承認する項目

1. CPython 3.13 x64 のwingetによるユーザー単位インストール（外部通信、ダウンロード、PATH変更可能性を含む）。
2. uv のwingetによるユーザー単位インストール（外部通信、ダウンロード、PATH変更可能性を含む）。
3. `C:\AI_Control\projects\phase2_environment_test` の新規作成、専用仮想環境作成、pytestの外部取得と最小テスト。
4. 必要になった場合のみ、VS Code Python拡張機能の確認後の導入（現時点では未承認・未計画実行）。
5. 必要になった場合のみ、WSL診断を可能にする追加権限または実行条件（インストール・更新は含まない）。

重要操作は個別に承認を得る。未承認操作、管理者権限要求、削除、既存ファイルの上書き、Gitコミット・pushには進まない。
