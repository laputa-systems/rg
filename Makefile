.PHONY: lint test publish publish-dry-run

# Builds use Forge when it is on PATH (the buildlib forge tool installs it),
# and plain cargo otherwise.
CARGO ?= $(if $(shell command -v forge 2>/dev/null),forge,cargo)

lint:
	CARGO_BUILD_WARNINGS=deny $(CARGO) check --workspace --all-targets

test:
	$(CARGO) test --locked --workspace

LAPUTA_CRATES := -p laputa-globset -p laputa-ignore

publish:
	stuff publish cargo $(LAPUTA_CRATES)

publish-dry-run:
	stuff publish cargo $(LAPUTA_CRATES) --dry-run

# Builds and tests a Linux release linked against the pinned Crabc libc.
TARGET ?= $(shell uname -m)-unknown-linux-musl
.PHONY: release
release:
	bootstrap/buildlib-tasks tasks/build.xsh $(TARGET)

.PHONY: clean
clean:
	@if test -L ./target || { test -e ./target && ! test -d ./target; }; then \
	  printf '%s\n' 'make clean: ./target must be a local build directory' >&2; exit 1; \
	fi
	rm -rf -- ./target
