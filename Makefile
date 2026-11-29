.PHONY: run-all dev brew vim nvim test test-vim test-nvim

.DEFAULT_GOAL := run-all

run-all:
	make brew
	make dev
	source ~/.zshrc
	source ~/.zprofile

dev:
	./install/dev.sh

brew:
	./install/homebrew.sh

vim:
	./install/vim.sh

nvim:
	./install/nvim.sh

# editor config tests (throwaway home in tests/.home; first nvim run installs language servers)
test:
	./tests/run.sh all

test-vim:
	./tests/run.sh vim

test-nvim:
	./tests/run.sh nvim
