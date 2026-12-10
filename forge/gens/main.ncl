let gens = import gens in
{
  github =
    gens.defaults {
      ruleset = import "ruleset.yaml",
      tools = (import "mise.toml").tools,
      tasks = (import "mise.toml").tasks,
      script = import "github.py" as 'Text,
      job = import "gate-job.yaml",
    }
    & {
      needs
        | doc "Every other job of the CI workflow: the jobs the ci package declares and those the project adds"
        | default
        =
          let text = std.record.get_or ".github/workflows/ci.yml" "" gens.files in
          let written = if text == "" then {} else std.deserialize 'Yaml text in
          ci.jobs
          @ (std.record.get_or "jobs" {} written |> std.record.fields)
          |> std.array.filter (fun job => job != "loqui-gate")
          |> std.array.sort std.string.compare
          |> std.array.fold_left (fun kept job => if std.array.elem job kept then kept else kept @ [job]) [],
      outputs = {
        ".github/rulesets/loqui-gate.json" = {
          name = github.ruleset.name,
          target = github.ruleset.target,
          enforcement = github.ruleset.enforcement,
          bypass_actors = gens.freeze github.ruleset.bypass_actors,
          conditions = gens.freeze github.ruleset.conditions,
          rules = gens.freeze github.ruleset.rules,
        },
        ".loqui/forge/github.py" = github.script,
        ".github/workflows/ci.yml" = {
          jobs.loqui-gate = {
            "if" = github.job."if",
            needs = gens.freeze github.needs,
            runs-on = github.job.runs-on,
            timeout-minutes = github.job.timeout-minutes,
            steps = gens.freeze github.job.steps,
          },
        },
        "mise.toml" = { tools = github.tools, tasks = github.tasks },
      },
    },

  ci.jobs | Array String,

  hk.layers.forge =
    gens.defaults {
      fast.github-gate-job = { glob = [".github/workflows/**", ".github/rulesets/**"], check = "uv run --quiet --script .loqui/forge/github.py check .github/rulesets/loqui-gate.json" },
    },
}
