let gens = import gens in
{
  python =
    gens.defaults {
      tools = (import "mise.toml").tools,
      ruff = import "ruff.toml" as 'Text,
      ty = import "ty.toml",
      hk = import "hk.pkl" as 'Text,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      outputs = {
        ".loqui/hk/python.pkl" = python.hk,
        ".loqui/python/ruff.toml" = python.ruff,
        "ty.toml" = python.ty,
        "ruff.toml" | gens.Seed = import "project-ruff.toml" as 'Text,
        "mise.toml" = { tools = python.tools, tasks = python.tasks },
      },
    },

  hk.layers.python | default = true,
}
