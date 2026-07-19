# Pythonプロジェクト安全ルール

- 作業対象ディレクトリ外へ書き込まない。
- 既存ファイルを無断で削除しない。
- 20ファイル超または合計500行超の削除は大量削除とし、実行直前の追加承認を得る。
- 認証情報、パスワード、APIキー、トークンを記録せず、`.env`をcommitしない。
- テストなしで完了扱いにしない。ruff check、ruff format --check、mypy、pytestを実行し、修正後は再テストする。
- 作業前後のSafety CheckとGit差分確認を必須とする。
- 承認済みPhaseでは成果物を明示的にstagingし、ローカルcommitまで実施する。
- push、remote変更、merge、rebase、reset、force、amend、履歴改変を行わない。
- 管理者権限、永続環境変数、Windows設定、グローバル設定を変更しない。
- Phase結果レポートを作成し、テスト、Git状態、rollback方法を記録する。
- 同一原因の失敗が3回連続した場合は追加試行せず、事実と影響を記録して停止する。
- `hooks`のpre-commitとpre-pushを無効化、迂回、または`--no-verify`で回避しない。誤検知はallowlistへの個別パス追加をレビュー対象として扱う。
