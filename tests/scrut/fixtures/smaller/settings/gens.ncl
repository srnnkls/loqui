let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.gh-settings
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  github-actions.checks = ["test"],
}
