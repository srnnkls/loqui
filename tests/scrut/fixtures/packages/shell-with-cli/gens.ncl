let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.bash
& loqui.cli
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
}
