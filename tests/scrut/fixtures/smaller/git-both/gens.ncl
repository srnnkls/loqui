let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.git
& loqui.hk
& loqui.gh-settings
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
}
