let gens = import gens in
{
  github =
    gens.defaults {
      ruleset = import "ruleset.yaml",
      tools = (import "mise.toml").tools,
      tasks = (import "mise.toml").tasks,
      script = import "github.py" as 'Text,
      hk = import "hk.pkl" as 'Text,
    }
    & {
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
        ".loqui/hk/forge.pkl" = github.hk,
        "mise.toml" = { tools = github.tools, tasks = github.tasks },
      },
    },

  hk.layers.forge | default = true,
}
