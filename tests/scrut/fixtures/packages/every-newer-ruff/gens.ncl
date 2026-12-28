let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.python
& loqui.elisp
& loqui.zig
& loqui.bash
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  mise.tools.ruff = "0.17.7",
}
