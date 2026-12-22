#!/bin/bash
# 新しい Mac 向けの初期セットアップ。何度実行してもよい。
set -eu
cd "$(dirname "$0")"

if ! command -v brew >/dev/null 2>&1; then
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    echo "先に Homebrew を入れてください: https://brew.sh" >&2
    exit 1
  fi
fi

brew bundle --file=Brewfile || echo "一部のパッケージを入れられませんでした。上のログを確認してください。" >&2

clone() { [ -d "$2" ] || git clone --depth 1 "$1" "$2"; }
clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
for p in zsh-autosuggestions zsh-syntax-highlighting; do
  clone "https://github.com/zsh-users/$p.git" "$HOME/.oh-my-zsh/custom/plugins/$p"
done

[ -f "$HOME/.vim/autoload/plug.vim" ] || curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim

if [ ! -f "$HOME/.gitconfig.local" ]; then
  read -r -p "Git の user.name: " name
  read -r -p "Git の user.email: " email
  git config --file "$HOME/.gitconfig.local" user.name "$name"
  git config --file "$HOME/.gitconfig.local" user.email "$email"
fi

./install.sh

vim +PlugInstall +qall
command -v mise >/dev/null 2>&1 && mise install

echo "完了しました。ターミナルを開き直してください。"
