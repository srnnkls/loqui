let loqui = import loqui in
{
  name = "loqui",
  gens = "0.1",
  packages = {
    common = "gens/common",
    ci = "gens/ci",
    ai = "gens/ai",
    bash = "gens/bash",
    elisp = "gens/elisp",
    git = "gens/git",
    go = "gens/go",
    python = "gens/python",
    rust = "gens/rust",
    zig = "gens/zig",
  },
}
& loqui.common
& loqui.ci
& loqui.python
& {
  license.terms = 'Mit { holder = "Sören Nikolaus", year = "2025" },
  mise.tasks."test:pytest" = {},
  # The guides carry Python examples.
  hk.layers.python.fast =
    let fast = loqui.python.hk.layers.python.fast in
    {
      python-ruff.glob = fast.python-ruff.glob @ ["**/*.md"],
      python-format.glob = fast.python-format.glob @ ["**/*.md"],
    },
  hk.layers.nickel.fast.nickel-format = {
    glob = ["**/*.ncl"],
    exclude = [".gens/**"],
    check = "nickel format --check {{ files }}",
    fix = "nickel format {{ files }}",
  },
  github-actions.workflow.jobs.gate = { strategy.matrix.os = ["ubuntu-latest"], timeout-minutes = 15 },
}
