# dotfiles

## Mac

1. [Homebrew](https://brew.sh) を入れる
2. clone してセットアップする（clone 先は移動しないこと。リンクが切れる）

```sh
git clone https://github.com/kenta02/dotfiles.git ~/dotfiles
~/dotfiles/setup-mac.sh
```

設定ファイルのリンクだけなら `./install.sh`。
すでに `~/dotfiles` がある場合は、別の場所に clone する。

## Windows

1. 設定 > システム > 開発者向け で「開発者モード」を有効にする
2. PowerShell 7 と Git を入れて、ターミナルを開き直す

```powershell
winget install --id Microsoft.PowerShell --exact
winget install --id Git.Git --exact
```

3. PowerShell 7（`pwsh`）で実行する

```powershell
git clone https://github.com/kenta02/dotfiles.git $HOME\dotfiles
pwsh -ExecutionPolicy Bypass -File $HOME\dotfiles\setup-windows.ps1
```

4. vim で `:PlugInstall` を実行する

zsh、tig、mise の設定と `Brewfile` は Mac 専用。
フォントは必要に応じて手動で入れる。

## WSL

```sh
git clone https://github.com/kenta02/dotfiles.git ~/dotfiles
~/dotfiles/setup-wsl.sh
```

starship、Vim、Claude Code のステータスラインの設定をリンクする。
starship と `jq` などは先に入れておく（足りないものは実行時に表示される）。
`install.sh` は Mac 向けなので、WSL では使わない。
アイコンの表示には、ターミナル側で Nerd Font の指定が必要。

## Claude Code のステータスライン

`.claude/statusline.sh` は Powerline 風の表示（リポジトリ、ブランチ、モデル、コンテキスト使用率）。
`jq` と Nerd Font が必要。セットアップ後、`~/.claude/settings.json` に次を追加する。

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline.sh"
}
```

Windows では `command` を次にする（`<ユーザー名>` は置き換える）。

```
C:/PROGRA~1/Git/bin/bash.exe C:/Users/<ユーザー名>/.claude/statusline.sh
```

## 手動で行うこと

- `gh auth login`、SSH 鍵の作成
- VS Code の設定と拡張機能の同期（Windows）

## 更新するとき

- パッケージの一覧: `brew bundle dump --force --file=Brewfile`
- コミット前に `git diff` を確認する。設定ファイルはリンクされているので、ツールによる追記もそのまま差分になる
- このリポジトリは公開されている。トークンやパスワードは書かない
