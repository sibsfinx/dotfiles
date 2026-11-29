#!/usr/bin/env bash
# Install the restored vim config: backs up an existing ~/.vimrc,
# links this repo's .vimrc, installs vim-plug from the repo copy,
# then installs plugins.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ -e "$HOME/.vimrc" ] && [ ! -L "$HOME/.vimrc" ]; then
  mv "$HOME/.vimrc" "$HOME/.vimrc.bak.$(date +%Y%m%d%H%M%S)"
fi
ln -sfn "$DOTFILES/.vimrc" "$HOME/.vimrc"

# Tagbar (F8) needs Universal Ctags; macOS ships BSD ctags, which Tagbar rejects
if ! ctags --version 2>/dev/null | grep -q "Universal Ctags"; then
  if command -v brew >/dev/null; then brew install universal-ctags
  else echo "install universal-ctags for Tagbar (F8)"; fi
fi

# glow renders the :Cheat cheatsheet
if ! command -v glow >/dev/null && command -v brew >/dev/null; then brew install glow; fi

mkdir -p "$HOME/.vim/autoload"
cp "$DOTFILES/vim/autoload/plug.vim" "$HOME/.vim/autoload/plug.vim"

vim -u "$HOME/.vimrc" -c 'PlugInstall --sync' -c 'qa!' || true
echo "vim config installed"
