let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ruff
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  ruff.line-length = 72,
}
