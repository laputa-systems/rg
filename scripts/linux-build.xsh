##! Build the static Linux rg of the checked-out commit on a Mac, in a ctrs workspace.
##!
##! Usage: make linux [CTRS=PATH]
##!
##! Runs the Linux build of .github/workflows/release.yml on a copy inside the ctrs VM, so the build
##! holds no host files open. Uncommitted edits are not built. Crates and compiled dependencies stay
##! in the volume rg-linux-cache. Writes target/linux/rg. CTRS needs the "workspace" command.

const TARGET = "aarch64-unknown-linux-musl"

const BUILD = r"""
musl-cargo build --locked --release --features pcre2 --bin rg -Z build-std=std -Z build-std-features= --target "$MUSL_TARGET"
verify-static-elf "$CARGO_TARGET_DIR/$MUSL_TARGET/release/rg"
mkdir out
cp "$CARGO_TARGET_DIR/$MUSL_TARGET/release/rg" out/rg
"""

on INT [process] { exit 130 }
on TERM [process] { exit 143 }

# The release workflow owns the image pin.
proc toolchain(workflow: Path) -> Result[Str] {
  let pins = [line.trim().split(" ")[-1] for line in workflow.lines()? if line.trim().starts_with("MUSL_IMAGE: ")]
  fail f"expected one MUSL_IMAGE in {workflow}, pinned by digest" if pins.len() != 1 or "@sha256:" not in pins[0]
  Ok(pins[0])
}

cli main(ctrs: Str = "ctrs") {
  let here = p".".resolve()?
  let image = toolchain(here / ".github/workflows/release.yml")?
  let output = here / "target/linux"
  output.mkdir()
  let scratch = fs.tempdir_in(output)?
  let source = scratch.host_path()? / "rg"
  run git clone --quiet --depth 1 f"file://{here}" $source
  run $ctrs pull --quiet $image
  let volume = (run.text $ctrs workspace import $image $source).trim()
  defer { run $ctrs workspace rm $volume }
  let settings = [
    "--env", f"MUSL_TARGET={TARGET}", "--env", "MUSL_BUILD_MODE=release-static",
    "--env", "CARGO_HOME=/cache/cargo", "--env", "CARGO_TARGET_DIR=/cache/target",
    "--env", "GIT_CONFIG_COUNT=1", "--env", "GIT_CONFIG_KEY_0=safe.directory", "--env", "GIT_CONFIG_VALUE_0=/work",
  ]
  run $ctrs run --rm --init @settings -v f"{volume}:/work" -v "rg-linux-cache:/cache" -w /work $image sh -euc $BUILD
  run $ctrs workspace apply $image $volume $source
  (source / "out/rg").rename(to: output / "rg", overwrite: true)
  print f"{output}/rg"
}
