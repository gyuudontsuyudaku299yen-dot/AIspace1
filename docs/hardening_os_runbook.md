# OSハードニングRunbook

## 目的と注意

このRunbookはユーザーが内容を確認し、管理者PowerShellで手動実施する。CodexはPhase3Fで以下のコマンドを実行していない。対象アカウント名、許可パス、実行ファイルを実環境に合わせ、ACLのバックアップと復元テストを先に行う。

## 1. エージェント専用の標準ユーザーアカウント

例ではアカウント名を`AIControlAgent`とする。パスワードをコマンド行やファイルへ記録せず、対話入力またはWindowsの安全な管理画面を使う。

```powershell
# 管理者PowerShell。実行前にアカウント名を確認する。
$AgentAccount = 'AIControlAgent'
$SecurePassword = Read-Host 'New account password' -AsSecureString
New-LocalUser -Name $AgentAccount -Password $SecurePassword -Description 'Restricted AI_Control agent account'
Add-LocalGroupMember -Group 'Users' -Member $AgentAccount
```

`Administrators`へ追加しない。ユーザープロファイル全域に明示的Denyを設定するとWindowsやGitの動作を壊すため、まず専用アカウントで作業し、`C:\AI_Control`以外の業務データへ共有ACLを付与しない。既存ユーザーのプロファイルACLは変更しない。

## 2. ACLによる書き込み制限

### 事前バックアップ

```powershell
New-Item -ItemType Directory -Path C:\AI_Control\backup\acl -Force
icacls C:\AI_Control /save C:\AI_Control\backup\acl\ai_control_acl.txt /t /c
```

保存結果を確認してから変更する。継承無効化や広範囲のDenyは、復旧不能やWindowsサービス障害の原因になるため使用しない。

### AI_Controlへの権限付与例

```powershell
$AgentAccount = "$env:COMPUTERNAME\AIControlAgent"
icacls C:\AI_Control /grant "${AgentAccount}:(OI)(CI)M" /t /c
```

`M`は変更権限、`(OI)(CI)`はファイルと子ディレクトリへの継承である。対象が正確に`C:\AI_Control`であることを確認する。

### 検証

1. `AIControlAgent`でサインインする。
2. `C:\AI_Control\tmp\acl_test`へのファイル作成と削除が成功することを確認する。
3. 管理者が用意したユーザーデータを含まない専用拒否テストディレクトリで、書き込みが拒否されることを確認する。
4. デスクトップ、Documents、OneDrive等の既存ファイルを試験対象にしない。
5. `icacls C:\AI_Control`で意図したACEを確認する。

### 復元例

ACL復元は影響を理解した管理者だけが実行する。

```powershell
icacls C:\ /restore C:\AI_Control\backup\acl\ai_control_acl.txt /c
```

実環境で`/restore`の基準パスを事前検証する。曖昧な場合は実行せず、Windows管理者へ依頼する。

## 3. 外向き通信のallowlist

### 通信先の棚卸し

| 用途 | 候補 | 承認単位 |
|---|---|---|
| Git履歴バックアップ | `github.com` | Git実行ファイル、HTTPS 443、remote `backup` |
| Pythonパッケージ | `pypi.org`、`files.pythonhosted.org` | uv/Python実行ファイル、HTTPS 443 |
| AI API | OpenAIまたはAnthropicの公式API endpoint | 利用するクライアント実行ファイル、HTTPS 443 |

実際に不要な宛先は許可しない。GitHubやPyPIはIPが変動するため、固定IPルールだけの保守は困難である。

### Windows Defender Firewallの方針

Windows Firewallの標準コマンドはプログラムとIP/ポートの制御が中心で、動的なFQDN allowlistには運用上の制約がある。まず専用アカウント・sandboxで制限し、組織向けプロキシ、DNSフィルタ、WDAC等を将来対応候補とする。

検証環境で実行ファイル単位の送信許可を作る例:

```powershell
# 管理者PowerShell。実際の絶対パスを確認してから置換する。
$GitExe = 'C:\Program Files\Git\mingw64\bin\git.exe'
New-NetFirewallRule -DisplayName 'AIControl Git HTTPS' -Direction Outbound -Program $GitExe -Protocol TCP -RemotePort 443 -Action Allow
Get-NetFirewallRule -DisplayName 'AIControl Git HTTPS'
```

このAllowルールだけでは他通信を自動的に拒否しない。既定のOutbound Blockへの変更はシステム全体へ影響するため、本Runbookだけで即時実行せず、専用端末または組織ポリシーで段階検証する。

## 4. 検証チェックリスト

- [ ] 専用アカウントが標準ユーザーでAdministratorsに所属していない
- [ ] `C:\AI_Control`への必要最小限の変更権限がある
- [ ] ユーザーデータを含まない拒否テスト先への書き込みが拒否される
- [ ] ACLバックアップを安全に保管し、復元手順を別環境で確認した
- [ ] 許可する外部通信先、実行ファイル、ポート、目的を台帳化した
- [ ] 未許可通信が拒否または承認要求になる
- [ ] Git hooksの`pre-commit`と`pre-push`が有効である
- [ ] Codex sandboxが`C:\AI_Control`へ限定されている
- [ ] 管理者権限なしで通常の開発・テストが完了する

## ユーザー実施ステータス

Phase3F完了時点では未実施である。適用はユーザーの管理者操作と、個別環境での影響評価を必要とする。
