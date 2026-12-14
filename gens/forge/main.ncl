let gens = import gens in
# GitHub Actions' app ID, which a required check names as its source
let github_actions_integration_id = 15368 in
{
  mise = gens.defaults (import "mise.toml"),

  github =
    gens.defaults {
      # GitHub's ruleset REST API body.
      rulesets.ci =
        (import "ruleset.yaml")
        & {
          rules = [
            {
              type = "required_status_checks",
              parameters = {
                strict_required_status_checks_policy = false,
                do_not_enforce_on_create = false,
                required_status_checks =
                  ci.github.checks
                  |> std.array.map (fun check =>
                    { context = check, integration_id = github_actions_integration_id }
                  ),
              },
            },
          ],
        },
      actions = { default_workflow_permissions = "read", can_approve_pull_request_reviews = true },
    }
    & {
      outputs = {
        ".github/settings.yml" = {
          version = 1,
          rulesets = gens.freeze (std.record.values github.rulesets),
          actions = github.actions,
        },
      },
    },

  ci.github.checks | Array String,
}
