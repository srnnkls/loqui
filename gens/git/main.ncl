let gens = import gens in
# GitHub Actions' app ID, which a required check names as its source
let github_actions_integration_id = 15368 in
{
  mise = gens.defaults (import "mise.toml"),

  gh-settings =
    gens.defaults {
      version = 1,
      rulesets.ci =
        (import "ruleset.yaml")
        & {
          rules.required_status_checks.parameters = {
            strict_required_status_checks_policy = false,
            do_not_enforce_on_create = false,
          },
        },
      actions = {
        default_workflow_permissions = "read",
        can_approve_pull_request_reviews = true,
      },
    }
    & {
      rulesets
        | doc m%"
          GitHub's rulesets by name, each a ruleset REST API body whose `rules` are keyed by
          rule type: `gh-settings.rulesets.ci.rules.required_signatures = {}`
        "%,

      outputs =
        let ruleset_body = fun key ruleset =>
          let keyed = std.record.get_or "rules" {} ruleset in
          let rules =
            if !std.is_record keyed then
              std.fail_with "gh-settings.rulesets.%{key}.rules: key the rules by type, as `rules.required_signatures = {}`"
            else
              keyed
              |> std.record.to_array
              |> std.array.map (fun { field, value } => { type = field } & value)
          in
          std.record.update "rules" rules ruleset
        in
        {
          ".github/settings.yml" = {
            version = gh-settings.version,
            rulesets =
              gh-settings.rulesets
              |> std.record.map ruleset_body
              |> std.record.values
              |> gens.freeze,
            actions = gh-settings.actions,
          },
        },
    },

  gh-settings.rulesets.ci.rules.required_status_checks.parameters.required_status_checks
    | default
    =
      github-actions.checks
      |> std.array.map (fun check =>
        { context = check, integration_id = github_actions_integration_id }
      ),

  github-actions.checks | Array String,
}
