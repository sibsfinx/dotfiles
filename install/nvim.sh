#!/usr/bin/env bash
# Install the LazyVim config: links this repo's nvim/ to ~/.config/nvim
# (backing up an existing one), then installs plugins and tools.
# Your ~/.vimrc is not touched, so plain `vim` keeps the classic config.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

command -v nvim >/dev/null || { echo "install neovim first: brew install neovim"; exit 1; }

# lazygit for ,gg; tree-sitter CLI so nvim-treesitter can build parsers on the first run
if command -v brew >/dev/null; then
  for f in lazygit tree-sitter-cli; do brew list "$f" >/dev/null 2>&1 || brew install "$f"; done
else
  echo "install lazygit and tree-sitter-cli for ,gg and syntax parsers"
fi
mkdir -p "$(dirname "$CFG")"
if [ -e "$CFG" ] && [ ! -L "$CFG" ]; then
  mv "$CFG" "$CFG.bak.$(date +%Y%m%d%H%M%S)"
fi
ln -sfn "$DOTFILES/nvim" "$CFG"

nvim --headless "+Lazy! restore" +qa

# markdown-preview fetches its binary in the background, and the headless run above
# can exit before the download finishes; fetch it again in the foreground
MP="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy/markdown-preview.nvim/app"
if [ -x "$MP/install.sh" ]; then "$MP/install.sh" >/dev/null 2>&1 || echo "markdown-preview: run :call mkdp#util#install() in nvim"; fi
echo "nvim config installed. Open nvim once to let Mason install the language servers."
