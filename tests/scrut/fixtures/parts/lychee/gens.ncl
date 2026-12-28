let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  lychee = loqui.agents.lychee,
  lychee = {
    pages = ["**/*.md"],
    config.exclude = ["^https://example\\.com/"],
  },
}
