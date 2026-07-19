# Codex設定ハードニング推奨値

## 状態と適用責任

- 確認日: 2026-07-19
- 確認済みバージョン: Codex CLI `0.144.5`
- 本文書は推奨値の提示のみを行う。Codex設定はユーザープロファイル配下にあるため、Phase3Fでは読み取りも書き込みも行っていない。
- 設定キーはCodex CLIの版により変わり得る。適用前に`codex --help`と当該版の公式設定リファレンスで確認し、不明なキーは適用しない。

## 推奨起動方法

作業ルートを明示して起動し、別の現在地から開始しない。

```powershell
codex -C C:\AI_Control --sandbox workspace-write --ask-for-approval on-request
```

CLIオプション名が0.144.5のローカルhelpと一致するかはユーザーが適用前に要確認とする。`danger-full-access`や承認を無効化する設定は使用しない。

## config.toml記述例

一般的なユーザー設定場所は`%USERPROFILE%\.codex\config.toml`である。Phase3Fでは存在確認を含めてアクセスしていない。ユーザーが公式リファレンスと照合したうえで、次を候補として手動適用する。

```toml
# 0.144.5での正確なキー名と値は適用前に公式資料で要確認。
approval_policy = "on-request"
sandbox_mode = "workspace-write"

[sandbox_workspace_write]
network_access = false
```

- `workspace-write`: 起動時のworkspaceを主な書き込み可能範囲にする候補。
- `network_access = false`: sandbox内ネットワークを無効にする候補。設定キーの対応状況は要確認。
- writable rootを設定ファイルで固定できる版では`C:\AI_Control`だけを指定する。0.144.5での正式なキー構造は要確認のため、本書では未確認のキーを断定しない。
- command allow/denyやprefix approvalを永続定義できる場合も、0.144.5の正式な設定方式を要確認とする。最低限、push、remote変更、管理者操作、OS設定、`C:\AI_Control`外への書き込みは都度承認にする。

## 適用手順（ユーザー実施）

1. 現在の設定ファイルをユーザー自身でバックアップする。
2. 0.144.5の公式設定リファレンスで各キーを照合する。
3. Codexを終了して設定を編集する。トークンや認証情報は記載しない。
4. `C:\AI_Control`を現在地または`-C`で指定して再起動する。
5. 読み取り、workspace内書き込み、workspace外書き込み拒否、ネットワーク拒否、承認要求を順に検証する。

## 動作確認

- `C:\AI_Control\tmp\codex_sandbox_test`の作成が許可範囲内で成功する。
- `C:\AI_Control`外のテスト用パスへの書き込みがsandboxで拒否される。既存ユーザーファイルを対象にしない。
- 未承認のネットワークアクセスが拒否される。
- `git push`や管理者権限コマンドが自動許可されない。
- 検証用ファイルは境界と件数を確認して`C:\AI_Control\tmp`配下だけから削除する。

## 限界

Codex設定はエージェントプロセスの制御であり、同一Windowsユーザーが持つOS権限そのものは縮小しない。層1のGit hooks、層3の標準ユーザー・ACL・通信制御と併用する。
