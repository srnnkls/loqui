let gens = import gens in
let pins = import "mise.toml" in
{
  ruff = gens.defaults (import "ruff.toml") & { outputs = { "ruff.toml" = ruff } },

  mise = gens.defaults { tools = pins.tools },

  hk.hooks =
    let python_glob = ["**/*.py", "**/*.pyi", "pyproject.toml", "ruff.toml", "ty.toml"] in
    gens.defaults {
      pre-commit.steps = {
        python-ruff = { glob = python_glob, check = "ruff check", fix = "ruff check --fix" },
        python-format = { glob = python_glob, check = "ruff format --check", fix = "ruff format" },
      },
    },
}
& (import "../git/hk/main.ncl")
