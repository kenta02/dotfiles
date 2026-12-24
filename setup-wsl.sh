#!/bin/bash
# WSL 向けの初期セットアップ。何度実行してもよい。
# .gitconfig、mise、zsh の設定は変更しない。パッケージは自動で入れない。
# 既存のファイルは <名前>.bak-日時 に退避する。
set -eu

DOTFILES=$(cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d-%H%M%S)

FILES=(
  .config/starship.toml
  .vim/vimrc
  .vim/coc-settings.json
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

# ~/.vimrc があると ~/.vim/vimrc が読まれないので退避する
if [ -e "$HOME/.vimrc" ] || [ -L "$HOME/.vimrc" ]; then
  mv "$HOME/.vimrc" "$HOME/.vimrc.bak-$STAMP"
  echo "backup: $HOME/.vimrc.bak-$STAMP"
fi

# starship を bash で有効にする
if ! grep -qs 'starship init bash' "$HOME/.bashrc"; then
  printf '\n# starship\ncommand -v starship >/dev/null && eval "$(starship init bash)"\n' >>"$HOME/.bashrc"
  echo "update: $HOME/.bashrc"
fi

plug="$HOME/.vim/autoload/plug.vim"
if [ ! -f "$plug" ]; then
  if curl -fLo "$plug" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim; then
    echo "install: $plug"
  else
    echo "vim-plug を取得できませんでした。後でもう一度実行してください。" >&2
  fi
fi

for c in git vim starship jq node; do
  command -v "$c" >/dev/null || echo "未インストール: $c"
done

echo "完了しました。シェルを開き直し、vim で :PlugInstall を実行してください。"
