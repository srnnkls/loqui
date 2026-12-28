let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.rustfmt
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  rustfmt.max_width = 72,
}
