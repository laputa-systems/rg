# rg

Fork of ripgrep. The program is the `rg` binary. Windows is not supported.

## Commands

`make clean` removes this checkout’s build output in `./target`. It refuses symlinks and ordinary files at those paths.

- Test: `make test`; lint: `make lint` (the CI entry points).
- Release build: `cargo build --release`.
- PCRE2: `cargo build --release --features pcre2`.
- Static ARM64 Linux build on a Mac: `make linux` (needs `ctrs workspace` and `xsh`).

`rust-toolchain.toml` pins the compiler. The MSRV is 1.96 (`Cargo.toml`
`rust-version`). `profile.release` strips symbols, uses fat LTO, and aborts
on panic.

## Map

- Install and build: `README.md`
- Search behavior: `GUIDE.md`
- Flag questions: `FAQ.md`
- Publishing binaries: `RELEASE-CHECKLIST.md`
- Open tickets: `work/tickets/`
- Security contact: [RIP-2](docs/rfc/RIP-2-security-contact.md)
- Help text and the man page: `crates/core/flags/doc/`
