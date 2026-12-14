# raymemory — common tasks. `make` (or `make help`) lists them.

.DEFAULT_GOAL := help
.PHONY: help build test test-native fmt clean

help: ## List the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "  %-12s %s\n", $$1, $$2}'

build: ## The native binary, ./raymemory
	rm -f raymemory
	ray build --native --release --no-stubs -o raymemory src/main.ray

test: ## Tests on the VM (against an in-process stand-in for rayvec)
	ray test

test-native: ## The same tests as native binaries
	ray test --native

fmt: ## Format the sources
	ray fmt -w src tests

clean: ## Remove the binary
	rm -f raymemory
