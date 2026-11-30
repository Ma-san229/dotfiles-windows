# dotfiles（chezmoi + mise / Windows）

## 新しい PC での復元

```powershell
winget install jdx.mise
mise use -g chezmoi
mise x chezmoi -- chezmoi init --apply <このリポジトリのURL>
```

`chezmoi apply` が以下を自動で行う。

1. `~/.config/mise/config.toml` を配置し `mise install`（Node / Python / uv / gh / op / cloudflared / wrangler / fzf など）
2. `$PROFILE` を `~/.config/powershell/profile.ps1` を読み込むローダーに置き換え（旧ファイルは `.bak-日時` で残す）
3. PSFzf モジュールを導入し、mise の shims をユーザー PATH の先頭に追加

Docker Desktop は mise の対象外なので `winget install Docker.DockerDesktop` で入れる。

## 管理しているファイル

| ターゲット | 内容 |
| --- | --- |
| `~/.config/mise/config.toml` | ツールのバージョンと非秘密の環境変数 |
| `~/.config/powershell/profile.ps1` | mise / fzf / zoxide / starship / エイリアス |
| `~/.config/starship.toml` | プロンプト |
| `~/.gitconfig` | Git（name / email は init 時の入力。delta / gh 認証） |
| `~/.wezterm.lua` | WezTerm |

## 日常の操作

```powershell
chezmoi edit ~/.config/mise/config.toml   # 編集
chezmoi diff                              # 適用前の差分
chezmoi apply                             # 反映（mise 設定が変われば mise install も走る）
mise upgrade                              # ツールを最新化
chezmoi cd                                # ソースへ移動して git commit / push
```

## 秘密情報

リポジトリには秘密を置かない。必要になったらテンプレートで 1Password から読む。

```
{{ onepasswordRead "op://Private/Cloudflare/credential" }}
```

マシン固有の PowerShell 設定は `~/.config/powershell/local.ps1`（管理外）に書く。
