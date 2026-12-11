let gens = import gens in
{
  mise =
    gens.defaults (import "mise.toml")
    & {
      outputs | not_exported = {
        "mise.toml" = mise,
        ".loqui/check-pins.py" = import "check-pins.py" as 'Text,
      },
    },

  ci =
    gens.defaults {
      workflow = import "ci.yml",
    }
    & {
      setup
        | doc m%"
          Steps packages add to the gate job by name;
          they run in name order between installing mise and the gate
        "%
        | default
        = {},
      setup.gens | default = { run = "mise run loqui:gens" },
      jobs | Array String | default = std.record.fields ci.workflow.jobs,
      outputs =
        let gate_steps = ci.workflow.jobs.gate.steps in
        let setup_steps = std.record.values ci.setup in
        {
          ".github/workflows/ci.yml" = {
            name = ci.workflow.name,
            on = gens.freeze ci.workflow.on,
            permissions = ci.workflow.permissions,
            concurrency = ci.workflow.concurrency,
            jobs.gate = {
              runs-on = ci.workflow.jobs.gate.runs-on,
              timeout-minutes = ci.workflow.jobs.gate.timeout-minutes,
              strategy = gens.freeze ci.workflow.jobs.gate.strategy,
              steps =
                gens.freeze (std.array.drop_last gate_steps @ setup_steps @ [std.array.last gate_steps]),
            },
          },
        },
    },

  hk =
    let Step = { .. } in
    let Steps = { _ | Step } in
    let Layer = {
      fast | Steps | default = {},
      heavy | Steps | default = {},
      fixers | Steps | default = {},
    }
    in
    {
      gate | default = import "gate.pkl" as 'Text,

      layers
        | doc m%"
          The hk steps each package, or the project under a name of its own, adds to the gate: fast
          and heavy run in the gate, fixers in `hk fix`, joined by every fast step with a fix, without
          its check
        "%
        | { _ | Layer }
        | default
        = {},

      hooks
        | doc m%"
          Hooks beside the gate's, by hk's hook name, each an hk `Hook` whose `steps` are hk `Step`s:
          `hk.hooks.post-checkout.steps.worktreeinclude = { check = "git worktreeinclude apply --quiet" }`
        "%
        | { _ | { steps | Steps | optional, .. } }
        | default
        = {},

      outputs =
        let built =
          hk.layers
          |> std.record.values
          |> std.array.map (fun layer =>
            let fixing = layer.fast |> std.record.filter (fun _ step => std.record.has_field "fix" step) in
            {
              fast = layer.fast,
              heavy = layer.heavy,
              fixers = (fixing |> std.record.map (fun _ step => std.record.remove "check" step)) & layer.fixers,
            }
          )
        in
        let group = fun name => built |> std.array.fold_left (fun steps layer => steps & layer."%{name}") {} in
        let data = std.serialize 'Json { fast = group "fast", heavy = group "heavy", fixers = group "fixers", hooks = hk.hooks } in
        { "hk.pkl" = "%{hk.gate}\nlocal data = ###\"\"\"\n%{data}\n\"\"\"###\n" },
    },

  license =
    let Notice = {
      holder | doc "The copyright holder named in the license files" | String,
      year | doc "The year of first publication named in the license files" | String,
    }
    in
    let Terms = [| 'Mit Notice, 'Apache2 Notice, 'MitOrApache2 Notice, 'Proprietary Notice |] in
    let SPDX = {
      Mit = "MIT",
      Apache2 = "Apache-2.0",
      MitOrApache2 = "MIT OR Apache-2.0",
      Proprietary = "LicenseRef-Proprietary",
    }
    in
    let tag = fun terms => (std.enum.to_tag_and_arg terms).tag in
    {
      terms
        | doc "The license and its notice"
        | Terms
        | gens.Init
        | default
        = 'MitOrApache2 { holder = gens.host.git.user, year = gens.host.date.year },
      spdx
        | doc "The SPDX expression of license.terms"
        | default
        = SPDX."%{tag terms}",
      private
        | doc "Whether license.terms grants no license, so no package may reach a public registry"
        | Bool
        | default
        = tag terms == "Proprietary",

      outputs =
        let mit = import "MIT.txt" as 'Template in
        let apache = import "Apache-2.0.txt" as 'Template in
        let proprietary = import "LicenseRef-Proprietary.txt" as 'Template in
        license.terms
        |> match {
          'Mit notice => { "LICENSE" | gens.Seed = mit notice },
          'Apache2 notice => { "LICENSE" | gens.Seed = apache notice },
          'MitOrApache2 notice => { "LICENSE-MIT" | gens.Seed = mit notice, "LICENSE-APACHE" | gens.Seed = apache notice },
          'Proprietary notice => { "LICENSE" | gens.Seed = proprietary notice },
        },
    },
}
