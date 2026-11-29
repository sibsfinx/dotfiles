#!/usr/bin/env bash
# Editor config tests: `make test` (both), `make test-vim`, `make test-nvim`.
# Runs vim and nvim against this repo's config in a throwaway home under
# tests/.home (plugins are cached there between runs), so your own ~/.vim,
# ~/.config/nvim and ~/.local/share/nvim are never touched.
set -uo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TESTS="$DOTFILES/tests"
WORK="$TESTS/.home"
mkdir -p "$WORK"
export LANG="${LANG:-en_US.UTF-8}" TERM="${TERM:-xterm-256color}"

failed=0

# run_tty SECONDS CMD...  run CMD in a pseudo-terminal (vim needs one), killed after SECONDS
run_tty() {
  local secs="$1"; shift
  perl -e 'alarm shift; exec @ARGV' "$secs" script -q /dev/null "$@" </dev/null >/dev/null 2>&1
}

report() { # report NAME RESULTS_FILE
  local name="$1" file="$2"
  echo "== $name"
  if [ ! -s "$file" ]; then
    echo "FAIL  $name tests did not finish (crashed or timed out)"
    failed=1
    return
  fi
  cat "$file"
  if grep -q '^FAIL' "$file"; then failed=1; fi
  echo "-- $(grep -c '^ok' "$file") passed, $(grep -c '^FAIL' "$file") failed"
}

test_vim() {
  local home="$WORK/vim"
  mkdir -p "$home/.vim/autoload"
  ln -sfn "$DOTFILES/.vimrc" "$home/.vimrc"
  cp "$DOTFILES/vim/autoload/plug.vim" "$home/.vim/autoload/plug.vim"
  HOME="$home" run_tty 600 vim -u "$home/.vimrc" -c 'PlugInstall --sync' -c 'qa!'
  local out="$WORK/vim-results.txt"
  rm -f "$out"
  HOME="$home" TEST_RESULTS="$out" run_tty 180 vim -u "$home/.vimrc" -i NONE \
    -c "source $TESTS/vim/test.vim"
  report vim "$out"
}

test_nvim() {
  local x="$WORK/nvim"
  mkdir -p "$x/config" "$x/data" "$x/state" "$x/cache"
  ln -sfn "$DOTFILES/nvim" "$x/config/nvim"
  export XDG_CONFIG_HOME="$x/config" XDG_DATA_HOME="$x/data" XDG_STATE_HOME="$x/state" XDG_CACHE_HOME="$x/cache"
  # lazy.nvim rewrites nvim/lazy-lock.json; keep the file exactly as it was before the run
  local lock="$DOTFILES/nvim/lazy-lock.json" saved="$WORK/lazy-lock.json.saved"
  cp "$lock" "$saved"
  # install exactly the way `make nvim` does (plugins pinned in lazy-lock.json, tools, markdown-preview)
  perl -e 'alarm shift; exec @ARGV' 900 "$DOTFILES/install/nvim.sh" >"$WORK/nvim-install.log" 2>&1 \
    || { echo "FAIL  install/nvim.sh failed, see $WORK/nvim-install.log"; failed=1; }
  local out="$WORK/nvim-results.txt"
  rm -f "$out"
  # the first run also lets Mason install the language servers, which takes a few minutes
  TEST_RESULTS="$out" run_tty 900 nvim -c "luafile $TESTS/nvim/test.lua"
  cp "$saved" "$lock"
  report nvim "$out"
}

case "${1:-all}" in
  vim) test_vim ;;
  nvim) test_nvim ;;
  all) test_vim; test_nvim ;;
  *) echo "usage: $0 [vim|nvim|all]"; exit 2 ;;
esac
exit "$failed"
