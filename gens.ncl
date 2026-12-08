let loqui = import loqui in
{
  name = "loqui",
  gens = "0.1",
  packages = {
    common = "common/gens",
    bash = "bash/gens",
    elisp = "elisp/gens",
    forge = "forge/gens",
    go = "go/gens",
    python = "python/gens",
    rust = "rust/gens",
    zig = "zig/gens",
  },
}
& loqui.common
& loqui.python
& {
  license.terms = 'Mit { holder = "Sören Nikolaus", year = "2025" },
  python.tasks = {},
  # The guides carry Python examples.
  hk.layers.python.fast =
    let fast = loqui.python.hk.layers.python.fast in
    {
      python-ruff.glob = fast.python-ruff.glob @ ["**/*.md"],
      python-format.glob = fast.python-format.glob @ ["**/*.md"],
    },
  ci.workflow.jobs.gate = { strategy.matrix.os = ["ubuntu-latest"], timeout-minutes = 15 },
}
