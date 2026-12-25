Prefix: RIP
Next: 4

### RIP-2 · P3 · No security contact for this fork

- **Area:** Security
- **Where:** `README.md` Vulnerability reporting
- **Problem:** The only person named for vulnerability reports is Andrew Gallant, who maintains BurntSushi/ripgrep. He does not publish this fork's prerelease binaries. A report about those binaries has nowhere private to go.
- **Recommendation:** Publish a contact for this repository and point the README at that contact only.
- **Fix with:** none
- **Effort:** S
- **Design:** [docs/rfc/RIP-2-security-contact.md](docs/rfc/RIP-2-security-contact.md)

### RIP-3 · P3 · Terminal version output omits the maintainer footer

- **Area:** Owned-tool CLI
- **Where:** `crates/core/flags/doc/owned.footer`; `crates/core/flags/doc/version.rs`; https://github.com/joshuarli/usr/blob/728d4a2b/dotfiles/base/.agents/standards/design-cli.md#owned-tools
- **Problem:** `rg --version` prints its version without the maintainer footer that the owned-tool contract asks for on a terminal.
- **Recommendation:** On a terminal, end the version output with the maintainer footer once. Keep the redirected output as it is, because scripts read it. Test both on a PTY and redirected.
- **Acceptance:** A PTY test and a redirected test cover the version output, and the next release prints it.
- **Fix with:** none
- **Effort:** S

