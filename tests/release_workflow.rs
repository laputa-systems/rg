#[test]
fn release_builds_pass_pcre2() {
    let workflow = include_str!("../.github/workflows/release.yml");
    let macos = step_run(workflow, "Build macOS release")
        .expect("missing step Build macOS release");
    let macos: Vec<&str> =
        macos.split_whitespace().filter(|token| *token != "\\").collect();
    assert_release_flags("macOS", &macos);
    assert!(macos.contains(&"--target"), "macOS dropped --target: {macos:?}");

    let linux = step_run(workflow, "Build and test the Linux release")
        .expect("missing step Build and test the Linux release");
    assert_eq!(linux, "make release TARGET=\"$TARGET\"");
    let task = include_str!("../tasks/build.xsh");
    let release = task
        .lines()
        .find_map(|line| line.strip_prefix("const RELEASE = ["))
        .and_then(|line| line.strip_suffix(']'))
        .expect("tasks/build.xsh must define RELEASE on one line");
    let release: Vec<&str> =
        release.split(", ").map(|argument| argument.trim_matches('"')).collect();
    assert_release_flags("Linux", &release);
}

fn assert_release_flags(system: &str, arguments: &[&str]) {
    for pair in [["--features", "pcre2"], ["--bin", "rg"]] {
        assert!(
            arguments.windows(2).any(|found| found == pair),
            "{system} must pass {pair:?}: {arguments:?}",
        );
    }
    for required in ["--locked", "--release"] {
        assert!(
            arguments.contains(&required),
            "{system} dropped {required}: {arguments:?}",
        );
    }
}

fn step_run(workflow: &str, name: &str) -> Option<String> {
    let header = format!("- name: {name}");
    let mut lines = workflow.lines().skip_while(|line| line.trim() != header);
    let indent = lines.next()?.find('-')?;
    let mut command = String::new();
    let mut in_run = false;
    for line in lines {
        let trimmed = line.trim();
        let column = line.len() - line.trim_start().len();
        if !trimmed.is_empty() && column <= indent {
            break;
        }
        if in_run {
            command.push_str(trimmed);
            command.push('\n');
        } else if let Some(rest) = trimmed.strip_prefix("run:") {
            let rest = rest.trim();
            if rest != "|" {
                return Some(rest.to_string());
            }
            in_run = true;
        }
    }
    in_run.then_some(command)
}
