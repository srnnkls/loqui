let gens = import gens in
let pins = import "mise.toml" in
{
  mise.tasks."test:pytest" | default = pins.tasks."test:pytest",

  fas.guides.python =
    gens.defaults { title = "Python", path = "guides/python/README.md", files = "\\.pyi?$" },

  hk.hooks =
    let python_glob = ["**/*.py", "**/*.pyi", "pyproject.toml", "ruff.toml", "ty.toml"] in
    if mise.tasks."test:pytest" == {} then
      {}
    else
      gens.defaults { check.steps.python-test = { glob = python_glob, check = "mise run test:pytest" } },
}
& (import "../ruff/main.ncl")
& (import "../ty/main.ncl")
