.PHONY: test lint typecheck fmtcheck fmt package wasm clean build-standalone install-standalone

test: wasm
	# yarn test

lint: wasm
	yarn lint

typecheck: wasm
	yarn typecheck

fmtcheck: clean
	yarn fmtcheck

fmt: clean
	yarn fmtwrite

package: wasm
	yarn package

CARGO_FLAGS ?= --dev

wasm: clean
	$(MAKE) CARGO_FLAGS=$(CARGO_FLAGS) OUT_DIR=$$(pwd)/out -C kanata-ls build

node_modules: package.json
	yarn install
	@touch $@

clean: node_modules
	rm -rf out
	mkdir -p out

# Build standalone LSP server for use with non-VS Code editors.
build-standalone: CARGO_FLAGS = --release
build-standalone: wasm
	yarn esbuild-server

# Install standalone LSP server to ~/.local/bin.
# The wrapper hardcodes the project path, so re-run after moving the repo.
install-standalone: build-standalone
	mkdir -p $(HOME)/.local/bin
	{ echo '#!/bin/sh'; echo 'exec node "$(CURDIR)/out/server.js" --stdio "$$@"'; } > $(HOME)/.local/bin/kanata-ls
	chmod +x $(HOME)/.local/bin/kanata-ls