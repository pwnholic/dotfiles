SHELL := /usr/bin/env fish

GENERATED := ./completions/gh.fish ./completions/omp.fish ./completions/avm.fish ./completions/surfpool.fish ./completions/solana.fish ./completions/fd.fish ./completions/rg.fish ./completions/bat.fish

.PHONY: all check fmt lint test

all: check

check: lint test

# Generated completions are excluded from formatting: their tools own the output.
fmt:
	@for f in (find . -name '*.fish'); contains -- $$f $(GENERATED); and continue; fish_indent --write $$f; end

lint:
	@for f in (find . -name '*.fish'); fish --no-execute $$f; or exit 1; end
	@for f in (find . -name '*.fish'); contains -- $$f $(GENERATED); and continue; fish_indent --check $$f; or exit 1; end

test:
	@for f in tests/*.test.fish; fish --no-config $$f; or exit 1; end
