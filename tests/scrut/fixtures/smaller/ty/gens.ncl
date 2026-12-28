let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ty
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  ty.rules.division-by-zero = "warn",
}
