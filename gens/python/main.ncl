let gens = import gens in
{
  python =
    gens.defaults {
      tools = (import "mise.toml").tools,
      ruff = import "ruff.toml" as 'Text,
      ty = import "ty.toml",
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      outputs = {
        ".loqui/python/ruff.toml" = python.ruff,
        "ty.toml" = python.ty,
        "ruff.toml" | gens.Seed = import "project-ruff.toml" as 'Text,
        "mise.toml" = { tools = python.tools, tasks = python.tasks },
      },
    },

  hk.layers.python =
    let python_glob = ["**/*.py", "**/*.pyi", "pyproject.toml", "ruff.toml", "ty.toml", ".loqui/python/ruff.toml"] in
    gens.defaults {
      fast = {
        python-ruff = { glob = python_glob, check = "ruff check", fix = "ruff check --fix" },
        python-format = { glob = python_glob, check = "ruff format --check", fix = "ruff format" },
        python-ty = { glob = python_glob, check = "ty check --error-on-warning" },
      },
      heavy.python-test = { glob = python_glob, check = "mise run test:pytest" },
    },
}
