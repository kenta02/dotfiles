#!/bin/bash
# このリポジトリの設定ファイルを $HOME にシンボリックリンクする。
# 既存のファイルは <名前>.bak-日時 に退避する。
set -eu

DOTFILES=$(cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)

FILES=(
  .zshrc
  .zprofile
  .gitconfig
  .tigrc
  .vim/vimrc
  .vim/coc-settings.json
  .config/wezterm/wezterm.lua
  .config/starship.toml
  .config/mise/config.toml
  .claude/statusline.sh
)

for f in "${FILES[@]}"; do
  src="$DOTFILES/$f"
  dest="$HOME/$f"
  [ "$(readlink "$dest" || true)" = "$src" ] && continue
  mkdir -p "$(dirname "$dest")"
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak-$STAMP"
    echo "backup: $dest.bak-$STAMP"
  fi
  ln -s "$src" "$dest"
  echo "link:   $dest"
done
