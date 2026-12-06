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
  license = { id = 'Mit, holder = "Sören Nikolaus", year = "2025" },
  python.tasks = {},
  ci.workflow.jobs.gate = { strategy.matrix.os = ["ubuntu-latest"], timeout-minutes = 15 },
}
