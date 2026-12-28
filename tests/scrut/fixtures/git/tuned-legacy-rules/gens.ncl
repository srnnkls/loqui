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
        rules.required_status_checks.parameters = {
          strict_required_status_checks_policy = true,
          required_status_checks = [
            { context = "gate (ubuntu-latest)", integration_id = 15368 },
            { context = "docs", integration_id = 15368 },
          ],
        },
        rules.required_linear_history = {},
        rules.required_deployments.parameters.required_deployment_environments = ["staging"],
      },
      signed = {
        target = "branch",
        enforcement = "active",
        conditions.ref_name.include = ["~ALL"],
        conditions.ref_name.exclude = [],
        rules = {
          required_signatures = {},
          non_fast_forward = {},
        },
      },
      tags = {
        target = "tag",
        enforcement = "disabled",
        conditions.ref_name.include = ["~ALL"],
        conditions.ref_name.exclude = [],
      },
      legacy = {
        target = "branch",
        enforcement = "active",
        rules = [{ type = "required_signatures" }],
      },
    },
    actions.can_approve_pull_request_reviews = false,
  },
  github-actions.checks = loqui.ci.github-actions.checks @ ["docs"],
}
