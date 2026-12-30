# Release

`.github/workflows/release.yml` is the release. It runs only on
`workflow_dispatch`. It does not run when you push a tag, and it does not
publish to crates.io.

1. Run `make test` on the commit you want to ship, push it, and wait for the
   `ci` and `lint` workflows to pass on it. The workflow's `preflight` job
   fails if any other workflow run on that commit is absent, red or incomplete.
2. Dispatch the `release` workflow on that commit.
3. The workflow builds `rg` for `aarch64-apple-darwin`,
   `x86_64-unknown-linux-musl`, and `aarch64-unknown-linux-musl`, with
   `cargo build --locked --release --features pcre2 --bin rg`. The Linux
   builds run `make release`: Buildlib links the static Crabc libc pinned in
   `tasks/crabc.lock.json`, compiles PCRE2 against its headers, and runs the
   tests linked the same way. CI runs the same command.
4. The `release` job rejects a Linux ELF that has an interpreter, a `NEEDED`
   entry, a glibc or `libgcc_s` dependency, or GCC-built objects. It then
   writes three deterministic tar.xz archives and `SHA256SUMS`, and creates
   the prerelease tag `release-<sha>`. It fails if the commit is not ahead of
   the previous release.

Do not `cargo publish` this tree as `ripgrep`. That name is the upstream
crate. `pkg/brew/ripgrep-bin.rb` and `ci/sha256-releases` still describe
upstream tarballs. This workflow does not update them.
