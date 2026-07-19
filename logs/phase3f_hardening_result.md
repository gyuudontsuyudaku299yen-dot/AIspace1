# Phase3F結果レポート

## Phase名

Phase3F「技術的強制によるハードニング」

## 実施日時

2026-07-19 13:14:13 +09:00

## 目的

Git hooks、Codex設定推奨値、OSハードニングRunbookの3層を整備し、不正pushと秘密情報commitを自動拒否し、作業範囲をsandboxとOS権限で制限できる構造を用意する。

## 開始状態

- branch: `main`
- commit: `707bf79c9d3ea287ccf3919e4efe77d91661bcf0`
- message: `merge: Phase3E operation rules and backup workflow`
- Working Tree: Clean
- tag: `phase3e-done`が開始commitと一致
- remote: `backup` 1件
- 開始タグ: `phase3f-start`
- 作業ブランチ: `phase3f`

## 実施内容

- ルート`hooks`にpre-commit、pre-push、秘密情報検査allowlistを実装した。
- ローカルリポジトリ設定だけに`core.hooksPath=hooks`を設定した。
- Pythonテンプレートにも同じhook構成を追加し、`-InitGit`時にhooksPathを設定するよう生成スクリプトを更新した。
- Codex CLI 0.144.5向けのsandbox・承認・ネットワーク設定候補を文書化した。不確かな設定キーは「要確認」とした。
- 専用標準ユーザー、ACL、ファイアウォール、検証チェックリストを含むOS Runbookを作成した。
- 3層防御をAGENTS.md、承認境界、標準workflowへ反映した。

## ファイル

- 作成:
  - `hooks/pre-commit`
  - `hooks/pre-push`
  - `hooks/secret-scan-allowlist.txt`
  - `docs/hardening_codex_config.md`
  - `docs/hardening_os_runbook.md`
  - `scripts/verify_hardening.ps1`
  - `templates/python_project_template/hooks/pre-commit`
  - `templates/python_project_template/hooks/pre-push`
  - `templates/python_project_template/hooks/secret-scan-allowlist.txt`
  - `logs/phase3f_hardening_result.md`
- 更新:
  - `AGENTS.md`
  - `docs/approval_boundaries.md`
  - `docs/standard_development_workflow.md`
  - `scripts/new_python_project.ps1`
  - `templates/python_project_template/AGENTS.md`
  - `templates/python_project_template/README.md`
- 削除: なし（Git管理対象）

## 検証結果

- `verify_hardening.ps1`: 18 PASS / 0 FAIL
- root `core.hooksPath=hooks`: PASS
- pre-push backup branch許可: PASS
- pre-push tag許可: PASS
- pre-push origin拒否: PASS
- pre-push backup以外のbranch拒否: PASS
- pre-commitのpassword、secret、api_key、token、AWS、GitHub PAT 2形式、秘密鍵ヘッダ検出: 全PASS
- `.env`拒否: PASS
- 正常ファイル通過: PASS
- 実際のテストcommitでhook起動: PASS
- レビュー済みallowlist回避: PASS
- テンプレート生成、初期import、`core.hooksPath=hooks`、hook配置: PASS
- PowerShell構文解析: エラー0
- `git diff --check`: PASS
- 秘密情報パターン検査: 未検出
- 実push: なし（pre-pushは標準入力シミュレーションのみ）

## tmp削除記録

すべて削除直前に解決済み絶対パスが`C:\AI_Control\tmp\phase3f\`配下であることを確認した。

| 対象 | ファイル | ディレクトリ | bytes | 結果 |
|---|---:|---:|---:|---|
| `hardening-test` 初回 | 21 | 10 | 30,146 | 削除済み |
| `hardening-test` 2回目 | 46 | 23 | 31,325 | 削除済み |
| `hardening-test` 3回目 | 46 | 23 | 31,325 | 削除済み |
| `hardening-test` 最終 | 51 | 27 | 31,909 | 削除済み |
| `Phase3FTemplateTest` | 56 | 25 | 51,388 | 削除済み |
| 空の`tmp\phase3f` | 0 | 0 | 0 | 削除済み |

## Safety Check結果

- 作業対象: `C:\AI_Control`内
- hooksPath origin: `file:.git/config`（ローカルのみ）
- `--global`設定: 未使用
- Codex設定ファイル: 読み取り・書き込み未実施
- 管理者権限、Windows設定、ACL、Firewall変更: 未実施
- remote追加・変更、push、merge、rebase、reset、force、amend: 未実施
- main: `phase3f-start`から不変
- tmpテストrepo: 削除済み
- 認証情報・トークン: 未検出

Codexバージョン確認コマンドは0.144.5を返したが、CLI自身がユーザープロファイル配下の一時領域を整理しようとしてアクセス拒否警告を出した。成功した外部変更は確認されていない。以後、同領域へアクセスしていない。

## Git

- branch: `phase3f`
- commit message予定: `feat: add hardening layer with git hooks and runbooks`
- commit hash: 本レポートを含むcommit自身のため、commit後の画面報告と`git log`で記録する。
- mainへのcommit: なし

## rollback方法

- 復元基点: tag `phase3f-start`（`707bf79c9d3ea287ccf3919e4efe77d91661bcf0`）
- commit後の取消しは追加承認を得て`git revert`を使用する。
- hooks無効化のためのhooksPath変更は安全制御変更のため追加承認を必要とする。
- 層2・層3は未適用のため、OS/Codex設定のrollbackは発生していない。

## 未解決事項・警告

- 層2はユーザー適用待ち。Codex 0.144.5の正式な設定キーを公式資料で照合する必要がある。
- 層3はユーザー実施待ち。管理者による影響評価、ACLバックアップ、段階検証が必要である。
- Git hooksは`--no-verify`やhooksPath改変をOSレベルでは防げないため、層2・層3との併用が必要である。

## ユーザー実施タスク一覧

1. `docs/hardening_codex_config.md`を読み、公式資料と照合してsandbox・承認・ネットワーク設定を適用する。
2. 適用後、workspace外書き込み、未承認ネットワーク、危険コマンドが拒否されることを安全なテスト対象で確認する。
3. `docs/hardening_os_runbook.md`を読み、専用標準ユーザーとACLを段階的に構築する。
4. Firewallまたは組織プロキシのallowlist方針を決定し、検証環境で試験する。

## ユーザーへのレビュー依頼事項

- pre-pushがremote `backup`のbackup branchとタグだけを許可すること
- pre-commitの検出パターンとallowlist手順が運用上妥当であること
- RunbookのACL・Firewall例を実環境へ適用する前に管理者がレビューすること
- Phase3Fをmainへno-ff mergeするか判断すること

## 次Phase候補

ユーザーレビュー後のmainへのno-ff merge、`phase3f-done`タグ作成、標準backup push。層2と層3の適用は別途ユーザー操作として実施する。

## 最終判定

PHASE3F_PASS_WITH_WARNINGS
