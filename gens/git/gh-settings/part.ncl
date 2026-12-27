let gens = import gens in
# GitHub Actions' app ID, which a required check names as its source
let github_actions_integration_id = 15368 in
{
  inputs
    | { checks }
    = {
      checks
        | doc "The CI checks a merge waits for, as GitHub names them; loqui.ci fills it where loqui.git is merged"
        | Array String,
    },

  mise = gens.defaults (import "mise.toml"),

  version | default = 1,

  actions =
    gens.defaults {
      default_workflow_permissions = "read",
      can_approve_pull_request_reviews = true,
    },

  rulesets
    | doc m%"
        GitHub's rulesets by name, each a ruleset REST API body whose `rules` are keyed by
        rule type: `gh-settings.rulesets.ci.rules.required_signatures = {}`
      "%
    | { _ | { rules | gens.Keyed "type" | optional, .. } }
    | gens.Keyed "name"
    =
      gens.defaults {
        ci =
          (import "ruleset.yaml")
          & {
            rules.required_status_checks.parameters = {
              strict_required_status_checks_policy = false,
              do_not_enforce_on_create = false,
            },
          },
      },

  rulesets.ci.rules.required_status_checks.parameters.required_status_checks
    | default
    =
      inputs.checks
      |> std.array.map (fun check => { context = check, integration_id = github_actions_integration_id }),

  outputs = {
    "mise.toml" = mise,
    ".github/settings.yml" = { include [version, actions, rulesets] },
  },
}
