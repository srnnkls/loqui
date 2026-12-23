let loqui = import loqui in
{
  name = "loqui",
  gens = "0.4.1",
  packages = {
    common = "gens/common",
    ci = "gens/ci",
    cli = "gens/cli",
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
& {
  license.terms = 'Mit { holder = "Sören Nikolaus", year = "2025" },
  hk.layers.nickel.fast.nickel-format = {
    glob = ["**/*.ncl"],
    exclude = [".gens/**"],
    check = "nickel format --check {{ files }}",
    fix = "nickel format {{ files }}",
  },
}
& loqui.ci
& {
  github-actions.workflow.jobs.gate = { strategy.matrix.os = ["ubuntu-latest"], timeout-minutes = 15 },
}
& loqui.cli
& loqui.python
& {
  mise.tasks."test:pytest" = {},
  # The guides carry Python examples.
  hk.layers.python.fast =
    let fast = loqui.python.hk.layers.python.fast in
    {
      python-ruff.glob = fast.python-ruff.glob @ ["**/*.md"],
      python-format.glob = fast.python-format.glob @ ["**/*.md"],
    },
}
