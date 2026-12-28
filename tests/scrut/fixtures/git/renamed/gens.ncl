let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.git
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  gh-settings.rulesets.signed = {
    name = "Signed commits",
    target = "branch",
    enforcement = "active",
    rules.required_signatures = {},
  },
}
