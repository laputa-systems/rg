.PHONY: lint test publish publish-dry-run

lint:
	CARGO_BUILD_WARNINGS=deny cargo check --workspace --all-targets

test:
	cargo test --locked --workspace

LAPUTA_CRATES := -p laputa-globset -p laputa-ignore

publish:
	stuff publish cargo $(LAPUTA_CRATES)

publish-dry-run:
	stuff publish cargo $(LAPUTA_CRATES) --dry-run

.PHONY: clean
clean:
	@if test -L ./target || { test -e ./target && ! test -d ./target; }; then \
	  printf '%s\n' 'make clean: ./target must be a local build directory' >&2; exit 1; \
	fi
	rm -rf -- ./target
