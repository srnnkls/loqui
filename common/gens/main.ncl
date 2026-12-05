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

  license = {
    id
      | doc "The project's license: 'Mit, 'Apache2 or 'MitOrApache2"
      | std.contract.Sequence [std.enum.TagOrString, [| 'Mit, 'Apache2, 'MitOrApache2 |]]
      | gens.Init
      | default
      = 'MitOrApache2,
    holder
      | doc "The copyright holder named in the license files"
      | String
      | gens.Init
      | default
      = gens.host.git.user,
    year
      | doc "The year of first publication named in the license files"
      | String
      | gens.Init
      | default
      = gens.host.date.year,
    spdx | default =
      license.id
      |> match {
        'Mit => "MIT",
        'Apache2 => "Apache-2.0",
        'MitOrApache2 => "MIT OR Apache-2.0",
      },

    outputs =
      let mit = (import "MIT.txt" as 'Template) { year = license.year, holder = license.holder } in
      let apache = (import "Apache-2.0.txt" as 'Template) { year = license.year, holder = license.holder } in
      license.id
      |> match {
        'Mit => { "LICENSE" | gens.Seed = mit },
        'Apache2 => { "LICENSE" | gens.Seed = apache },
        'MitOrApache2 => { "LICENSE-MIT" | gens.Seed = mit, "LICENSE-APACHE" | gens.Seed = apache },
      },
  },
}
