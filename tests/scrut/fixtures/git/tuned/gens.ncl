let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.git
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  gh-settings = {
    rulesets = {
      ci = {
        enforcement = "evaluate",
        conditions.ref_name.include = ["refs/heads/release"],
      },
    },
    actions.can_approve_pull_request_reviews = false,
  },
}
