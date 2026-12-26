let gens = import gens in
let pins = import "mise.toml" in
{
  ruff = gens.defaults (import "ruff.toml") & { outputs | not_exported = { "ruff.toml" = ruff } },

  ty = gens.defaults (import "ty.toml") & { outputs | not_exported = { "ty.toml" = ty } },

  mise =
    gens.defaults { tools = pins.tools }
    & { tasks."test:pytest" | default = pins.tasks."test:pytest" },

  fas.guides.python =
    gens.defaults { title = "Python", path = "guides/python/README.md", files = "\\.pyi?$" },

  hk.hooks =
    let python_glob = ["**/*.py", "**/*.pyi", "pyproject.toml", "ruff.toml", "ty.toml"] in
    gens.defaults {
      pre-commit.steps = {
        python-ruff = { glob = python_glob, check = "ruff check", fix = "ruff check --fix" },
        python-format = { glob = python_glob, check = "ruff format --check", fix = "ruff format" },
        python-ty = { glob = python_glob, check = "ty check --error-on-warning" },
      },
    }
    & (
      if mise.tasks."test:pytest" == {} then
        {}
      else
        gens.defaults { check.steps.python-test = { glob = python_glob, check = "mise run test:pytest" } }
    ),
}
& (import "../git/hk/main.ncl")
