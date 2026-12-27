let gens = import gens in
let pins = import "mise.toml" in
{
  ty = gens.defaults (import "ty.toml") & { outputs = { "ty.toml" = ty } },

  mise = gens.defaults { tools = pins.tools },

  hk.hooks =
    gens.defaults {
      pre-commit.steps.python-ty = {
        glob = ["**/*.py", "**/*.pyi", "pyproject.toml", "ruff.toml", "ty.toml"],
        check = "ty check --error-on-warning",
      },
    },
}
& (import "../git/hk/main.ncl")
