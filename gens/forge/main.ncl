let gens = import gens in
# GitHub Actions' app ID, which a required check names as its source
let github_actions_integration_id = 15368 in
{
  mise = gens.defaults (import "mise.toml"),

  git = {
    forge.github =
      gens.defaults {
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
            rule type: `git.forge.github.rulesets.ci.rules.required_signatures = {}`
          "%,
        rulesets.ci.rules.required_status_checks.parameters.required_status_checks
          | default
          =
            ci.github.checks
            |> std.array.map (fun check =>
              { context = check, integration_id = github_actions_integration_id }
            ),
      },

    outputs =
      let github = git.forge.github in
      let ruleset_body = fun key ruleset =>
        let keyed = std.record.get_or "rules" {} ruleset in
        let rules =
          if !std.is_record keyed then
            std.fail_with "git.forge.github.rulesets.%{key}.rules: key the rules by type, as `rules.required_signatures = {}`"
          else
            keyed
            |> std.record.to_array
            |> std.array.map (fun { field, value } => { type = field } & value)
        in
        std.record.update "rules" rules ruleset
      in
      {
        ".github/settings.yml" = {
          version = 1,
          rulesets =
            gens.freeze (github.rulesets |> std.record.map ruleset_body |> std.record.values),
          actions = github.actions,
        },
      },
  },

  ci.github.checks | Array String,
}
