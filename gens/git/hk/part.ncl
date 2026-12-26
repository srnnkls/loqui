let gens = import gens in
let Step = { .. } in
let Hook = { steps | { _ | Step } | default = {}, .. } in
let pushes_default_branch_or_lacks_merge_rules =
  let remote = "split(hook_args, ' ')[0]" in
  let remote_head = "%{remote} + '/HEAD'" in
  let has_merge_rules = "exec_ok('test -f .github/settings.yml')" in
  let knows_default_branch = "exec_ok('git rev-parse -q --verify ' + %{remote_head})" in
  let default_branch = "trim(exec('git rev-parse --abbrev-ref ' + %{remote_head}))[len(%{remote}) + 1:]" in
  "!%{has_merge_rules} || %{knows_default_branch} && hook_stdin contains (' refs/heads/' + %{default_branch} + ' ')"
in
{
  mise = gens.defaults (import "mise.toml"),

  gate | default = import "gate.pkl" as 'Text,

  hooks
    | doc m%"
      hk's hooks by name, each an hk `Hook` whose `steps` are hk `Step`s:
      `hk.hooks.pre-commit.steps.mdbook = { glob = ["docs/**"], check = "mdbook build" }`.
      `check` also runs every step of `pre-commit`, and `fix` the fix of each that has one
    "%
    | { _ | Hook }
    =
      gens.defaults {
        pre-commit = {
          fix = true,
          stage = true,
          fail_on_fix = true,
          # Checks read the working tree; stashing untracked files has corrupted worktrees.
          stash = "none",
          steps = {
            gens = { check = "gens sync --check", fix = "gens sync" },
            tool-lock = {
              glob = [
                "mise.toml",
                "mise.*.toml",
                ".mise.toml",
                ".config/mise/**",
                ".tool-versions",
                "mise.lock",
                "mise.*.lock",
              ],
              check = "mise lock --check --quiet",
              fix = "mise lock --quiet",
            },
            workflows = {
              glob = [
                ".github/workflows/**",
                ".github/dependabot.yml",
                ".github/dependabot.yaml",
                "**/action.yml",
                "**/action.yaml",
              ],
              # cargo-dist generates release.yml and rejects edits to it.
              exclude = [".github/workflows/release.yml"],
              check = "arbitre {{files}}",
              fix = "arbitre --fix {{files}}",
            },
          },
        },
        pre-push.steps.gate = {
          step_condition = pushes_default_branch_or_lacks_merge_rules,
          check = "hk check --all",
        },
        fix.fix = true,
      },

  outputs =
    let checks = hooks.pre-commit.steps in
    let fixers =
      checks
      |> std.record.filter (fun _ step => std.record.has_field "fix" step)
      |> std.record.map (fun _ step => std.record.remove "check" step)
    in
    let data = std.serialize 'Json (hooks & { check.steps = checks, fix.steps = fixers }) in
    {
      "mise.toml" = mise,
      "hk.pkl" = "%{gate}\nlocal data = ###\"\"\"\n%{data}\n\"\"\"###\n",
    },
}
