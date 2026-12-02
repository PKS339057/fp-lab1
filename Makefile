CABAL ?= cabal
GHC ?= ghc
HLINT ?= hlint
FOURMOLU ?= fourmolu
CABAL_OPTIONS := --with-compiler="$(GHC)"

.PHONY: build run test lint format format-check check repl

build:
	$(CABAL) build $(CABAL_OPTIONS) exe:fp-lab1

run:
	$(CABAL) run $(CABAL_OPTIONS) exe:fp-lab1

test: build
	$(CABAL) test $(CABAL_OPTIONS) --test-show-details=failures test:fp-lab1-test
	cd python && python3 -B -m unittest

lint:
	$(HLINT) src app test

format:
	$(FOURMOLU) --mode inplace src app test

format-check:
	$(FOURMOLU) --mode check src app test

check: format-check lint test

repl:
	$(CABAL) repl $(CABAL_OPTIONS) lib:fp-lab1
