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
        rules.required_status_checks.parameters.strict_required_status_checks_policy = true,
        rules.required_linear_history = {},
      },
    },
    actions.can_approve_pull_request_reviews = false,
  },
  github-actions.checks = loqui.ci.github-actions.checks @ ["docs"],
}
