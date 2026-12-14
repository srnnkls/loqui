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

  ci = {
    github =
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
        checks
          | doc m%"
            The checks the gate job reports, one per matrix combination, as GitHub names them:
            `gate (ubuntu-latest)`; a matrix with `include` or `exclude` sets them in `gens.ncl`
          "%
          | Array String
          | default
          =
            let gate = ci.github.workflow.jobs.gate in
            let name = std.record.get_or "name" "gate" gate in
            let matrix = std.record.get_or "matrix" {} (std.record.get_or "strategy" {} gate) in
            if std.record.has_field "include" matrix || std.record.has_field "exclude" matrix then
              std.fail_with "ci.github.checks: a matrix include or exclude changes the checks; set them in gens.ncl"
            else
              let combinations =
                std.record.fields matrix
                |> std.array.fold_left
                  (fun combos axis =>
                    combos
                    |> std.array.flat_map (fun combo => matrix."%{axis}" |> std.array.map (fun value => combo @ [std.to_string value]))
                  )
                  [[]]
              in
              if std.record.is_empty matrix then
                [name]
              else
                combinations |> std.array.map (fun values => "%{name} (%{std.string.join ", " values})"),
      },
    outputs =
      let workflow = ci.github.workflow in
      let gate_steps = workflow.jobs.gate.steps in
      let setup_steps = std.record.values ci.github.setup in
      {
        ".github/workflows/ci.yml" = {
          name = workflow.name,
          on = gens.freeze workflow.on,
          permissions = workflow.permissions,
          concurrency = workflow.concurrency,
          jobs.gate = {
            runs-on = workflow.jobs.gate.runs-on,
            timeout-minutes = workflow.jobs.gate.timeout-minutes,
            strategy = gens.freeze workflow.jobs.gate.strategy,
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
