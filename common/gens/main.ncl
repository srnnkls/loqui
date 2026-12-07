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
        | doc "Steps packages add to the gate job by name; they run in name order between installing mise and the gate"
        | { _ : Dyn }
        | default
        = {},
      jobs | Array String | default = std.record.fields ci.workflow.jobs,
      outputs =
        let gate_steps = ci.workflow.jobs.gate.steps in
        let added =
          ci.setup
          |> std.record.to_array
          |> std.array.sort (fun left right => std.string.compare left.field right.field)
          |> std.array.map (fun step => step.value)
        in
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
                gens.freeze (
                  std.array.slice 0 (std.array.length gate_steps - 1) gate_steps
                  @ added
                  @ [std.array.last gate_steps]
                ),
            },
          },
        },
    },

  hk = {
    layers | { _ : Bool } | default = {},

    outputs =
      let names = hk.layers |> std.record.filter (fun _name on => on) |> std.record.fields in
      let imports = names |> std.array.map (fun name => "import \"%{name}.pkl\"\n") |> std.string.join "" in
      let steps = fun field =>
        let spreads = names |> std.array.map (fun name => "...%{name}.%{field}") |> std.string.join "; " in
        "%{field}: Mapping<String, Config.Step> = new { %{spreads} }\n"
      in
      {
        ".loqui/hk/languages.pkl" =
          "import \"package://github.com/jdx/hk/releases/download/v2.14.0/hk@2.14.0#/Config.pkl\"\n"
          ++ imports
          ++ "\n"
          ++ steps "fast"
          ++ steps "heavy"
          ++ steps "fixers",
        "hk.pkl" | gens.Seed = import "project-hk.pkl" as 'Text,
      },
  },

  license =
    let Notice = {
      holder | doc "The copyright holder named in the license files" | String,
      year | doc "The year of first publication named in the license files" | String,
    }
    in
    {
      terms
        | doc "The project's license and its notice: 'Mit, 'Apache2 or 'MitOrApache2, each with { holder, year }"
        | [| 'Mit Notice, 'Apache2 Notice, 'MitOrApache2 Notice |]
        | gens.Init
        | default
        = 'MitOrApache2 { holder = gens.host.git.user, year = gens.host.date.year },
      spdx
        | doc "The SPDX expression of license.terms"
        | default
        = license.terms
        |> match {
          'Mit _ => "MIT",
          'Apache2 _ => "Apache-2.0",
          'MitOrApache2 _ => "MIT OR Apache-2.0",
        },

      outputs =
        let mit = import "MIT.txt" as 'Template in
        let apache = import "Apache-2.0.txt" as 'Template in
        license.terms
        |> match {
          'Mit notice => { "LICENSE" | gens.Seed = mit notice },
          'Apache2 notice => { "LICENSE" | gens.Seed = apache notice },
          'MitOrApache2 notice => { "LICENSE-MIT" | gens.Seed = mit notice, "LICENSE-APACHE" | gens.Seed = apache notice },
        },
    },
}
