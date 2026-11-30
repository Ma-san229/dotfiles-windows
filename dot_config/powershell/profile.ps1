# ============================================================
#  PowerShell プロファイル本体（chezmoi 管理）
#  ソース: ~/.local/share/chezmoi/dot_config/powershell/profile.ps1
#  $PROFILE（OneDrive 配下）はこのファイルを読み込むだけのローダー。
# ============================================================

# --- PATH の補完（新しいシェルを開く前でも動くように） ---
foreach ($d in @("C:\Program Files\WezTerm", "$env:LOCALAPPDATA\Microsoft\WinGet\Links", "$env:LOCALAPPDATA\Microsoft\WindowsApps")) {
    if ((Test-Path $d) -and ($env:Path -notlike "*$d*")) { $env:Path = "$env:Path;$d" }
}

# --- mise : ツール・環境変数の一元管理（最初に有効化する） ---
if (Get-Command mise -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
}

# --- PSReadLine : 履歴ベースの補完 ---
if ((Get-Module -ListAvailable PSReadLine) -and -not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView -EditMode Windows
    Set-PSReadLineOption -HistoryNoDuplicates
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
}

# --- fzf : Ctrl+T でファイル、Ctrl+R で履歴をあいまい検索 ---
if ((Get-Command fzf -ErrorAction SilentlyContinue) -and (Get-Module -ListAvailable PSFzf)) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# --- zoxide : z <部分一致> で移動、zi で fzf 選択 ---
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    (& zoxide init powershell | Out-String) | Invoke-Expression
}

# --- starship : プロンプト ---
if (Get-Command starship -ErrorAction SilentlyContinue) {
    (& starship init powershell --print-full-init | Out-String) | Invoke-Expression
}

# --- 置き換え系エイリアス（存在するときだけ） ---
if (Get-Command eza -ErrorAction SilentlyContinue) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza --icons --group-directories-first @args }
    function ll { eza -la --icons --git --group-directories-first @args }
    function lt { eza --tree --level=2 --icons @args }
}
if (Get-Command bat -ErrorAction SilentlyContinue) {
    Remove-Item Alias:cat -Force -ErrorAction SilentlyContinue
    function cat { bat --paging=never @args }
}
if (Get-Command lazygit -ErrorAction SilentlyContinue) { Set-Alias -Name lg -Value lazygit -Force }
if (Get-Command lazydocker -ErrorAction SilentlyContinue) { Set-Alias -Name lzd -Value lazydocker -Force }

# yazi で移動したディレクトリにシェルも追従する
function y {
    $tmp = (New-TemporaryFile).FullName
    yazi @args --cwd-file="$tmp"
    $cwd = Get-Content -Path $tmp -Encoding UTF8
    if (-not [string]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path) { Set-Location -LiteralPath (Resolve-Path -LiteralPath $cwd).Path }
    Remove-Item -Path $tmp
}

# chezmoi の短縮
function cz { chezmoi @args }

# ============================================================
#  開発統合環境エイリアス（旧 $PROFILE から移植）
# ============================================================

# --- terminal-code : Neovim + LazyVim ---
function terminal-code { nvim @args }
Set-Alias -Name tcode -Value terminal-code -Force

# --- terminal-browser : Browsh（描画に Firefox を使う） ---
function terminal-browser {
    $ff = "$env:USERPROFILE\scoop\apps\firefox\current\firefox.exe"
    if (-not (Test-Path $ff)) { $ff = (Get-Command firefox -ErrorAction SilentlyContinue).Source }
    if ($ff) { browsh --firefox.path $ff @args } else { browsh @args }
}
Set-Alias -Name tbrowser -Value terminal-browser -Force

# --- herdr : WezTerm のペイン分割でエージェント用ワークスペースを開く ---
function herdr {
    [CmdletBinding()]
    param(
        [int]$Panes = 3,
        [string]$Path = (Get-Location).Path
    )

    if (-not $env:WEZTERM_PANE) {
        Write-Host "herdr は WezTerm の中で実行してください。WezTerm を起動します..." -ForegroundColor Yellow
        Start-Process wezterm-gui -ArgumentList @('start', '--cwd', $Path)
        return
    }

    for ($i = 1; $i -lt $Panes; $i++) {
        $dir = if ($i -eq 1) { '--right' } else { '--bottom' }
        wezterm cli split-pane $dir --cwd $Path | Out-Null
    }
    Write-Host "workspace: $Panes ペインを $Path に展開しました (Ctrl+Shift+h/j/k/l で移動)" -ForegroundColor Green
}

# --- マシン固有の追記（chezmoi 管理外） ---
$local = Join-Path $HOME ".config/powershell/local.ps1"
if (Test-Path $local) { . $local }
