#Requires -Version 7
# Windows 向けの初期セットアップ。何度実行してもよい。
# シンボリックリンクを作るため、開発者モードを有効にしておくこと。
$ErrorActionPreference = 'Stop'

$packages = @(
    'Git.Git', 'vim.vim', 'wez.wezterm', 'Starship.Starship',
    'OpenJS.NodeJS.LTS', 'junegunn.fzf', 'jqlang.jq', 'GitHub.cli', 'Microsoft.VisualStudioCode'
)
foreach ($id in $packages) {
    winget install --id $id --exact --accept-source-agreements --accept-package-agreements
}

# インストール直後のツールを使えるように PATH を読み直す
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
    [Environment]::GetEnvironmentVariable('Path', 'User')

# リンク先 = リポジトリ内のファイル
$links = @{
    "$HOME\.gitconfig"                   = '.gitconfig'
    "$HOME\vimfiles\vimrc"               = '.vim\vimrc'
    "$HOME\vimfiles\coc-settings.json"   = '.vim\coc-settings.json'
    "$HOME\.config\wezterm\wezterm.lua"  = '.config\wezterm\wezterm.lua'
    "$HOME\.config\starship.toml"        = '.config\starship.toml'
    "$HOME\.claude\statusline.sh"        = '.claude\statusline.sh'
    "$($PROFILE.CurrentUserAllHosts)"    = 'powershell\profile.ps1'
}
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
foreach ($dest in $links.Keys) {
    $src = Join-Path $PSScriptRoot $links[$dest]
    $item = Get-Item -LiteralPath $dest -Force -ErrorAction SilentlyContinue
    if ($item -and $item.Target -eq $src) { continue }
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    if ($item) { Move-Item -LiteralPath $dest -Destination "$dest.bak-$stamp" }
    New-Item -ItemType SymbolicLink -Path $dest -Target $src | Out-Null
    Write-Host "link: $dest"
}

# ~/.wezterm.lua があると .config 側より優先されるので退避する
$oldWezterm = "$HOME\.wezterm.lua"
if (Test-Path -LiteralPath $oldWezterm) {
    Move-Item -LiteralPath $oldWezterm -Destination "$oldWezterm.bak-$stamp"
    Write-Host "backup: $oldWezterm.bak-$stamp"
}

$plug = "$HOME\vimfiles\autoload\plug.vim"
if (-not (Test-Path $plug)) {
    New-Item -ItemType Directory -Force -Path (Split-Path $plug) | Out-Null
    Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim' -OutFile $plug
}

if (-not (Test-Path "$HOME\.gitconfig.local")) {
    git config --file "$HOME\.gitconfig.local" user.name (Read-Host 'Git の user.name')
    git config --file "$HOME\.gitconfig.local" user.email (Read-Host 'Git の user.email')
}

Write-Host '完了しました。ターミナルを開き直し、vim で :PlugInstall を実行してください。'
