let gens = import gens in
{
  common =
    gens.defaults {
      gate = import "gate.pkl" as 'Text,
      mise = import "mise.toml",
      check-pins = import "check-pins.py" as 'Text,
    }
    & {
      outputs = {
        ".loqui/hk/gate.pkl" = common.gate,
        ".loqui/check-pins.py" = common.check-pins,
        "mise.toml" = common.mise,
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
      layers
        | doc m%"
          The hk steps each language package adds: fast and heavy run in the gate, fixers in `hk fix`,
          joined by every fast step with a fix, without its check
        "%
        | { _ | Layer }
        | default
        = {},

      outputs =
        hk.layers
        |> std.record.to_array
        |> std.array.map (fun { field = name, value = layer } =>
          let fixing = layer.fast |> std.record.filter (fun _ step => std.record.has_field "fix" step) in
          {
            field = ".loqui/hk/layers/%{name}.json",
            value = {
              fast = layer.fast,
              heavy = layer.heavy,
              fixers = (fixing |> std.record.map (fun _ step => std.record.remove "check" step)) & layer.fixers,
            },
          }
        )
        |> std.record.from_array
        & {
          ".loqui/hk/languages.pkl" = import "languages.pkl" as 'Text,
          "hk.pkl" | gens.Seed = import "project-hk.pkl" as 'Text,
        },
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
