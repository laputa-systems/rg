##! Build the Linux rg release against Crabc and test it. Run it with bootstrap/buildlib-tasks.
const RELEASE = ["build", "--locked", "--release", "--features", "pcre2", "--bin", "rg", "-Z", "build-std=std", "-Z", "build-std-features="]
const TEST = ["test", "--locked", "--quiet", "--workspace", "--features", "pcre2", "--lib", "--bins", "--tests", "-Z", "build-std=std"]

proc run_program(program: Str, arguments: List[Str]) -> Result[Unit, Error] {
  let status = process.run(process.command_argv(program, arguments))?
  exit status.shell_code()? unless status.ok
}

# Cargo for a Linux target that links the Crabc libc pinned in crabc.lock.json.
proc crabc_cargo(target: Str, options: List[Str], arguments: List[Str]) -> Result[Unit, Error] {
  let entry = f"{env.get("XSH_MODULE_PATH")?}/crabc_cargo.xsh"
  let xsh = p"/proc/self/exe".readlink()?.display()
  let pins = ["--lock", "tasks/crabc.lock.json", "--target", target, "--cache", ".work/crabc"]
  run_program(xsh, ["xsh", entry, "--", "--"] + pins + options + ["--"] + arguments)
}

# The tests run on this machine, so the target must have its architecture.
cli main(target: Str) {
  let supported = ["x86_64-unknown-linux-musl", "aarch64-unknown-linux-musl"]
  fail f"unsupported release target: {target}" unless target in supported
  let binary = f"target/{target}/release/rg"
  crabc_cargo(target, ["--binary", binary], RELEASE)?
  print fp"{binary}.crabc-link.json".read_text()?
  crabc_cargo(target, [], TEST)?
}
