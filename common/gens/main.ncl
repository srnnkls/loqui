let gens = import gens in
{
  common =
    gens.defaults {
      gate = import "gate.pkl" as 'Text,
      mise = import "mise.toml" as 'Text,
    }
    & {
      outputs = {
        ".loqui/hk/gate.pkl" = common.gate,
        ".config/mise/conf.d/loqui.toml" = common.mise,
      },
    },

  license = {
    id | std.contract.Sequence [std.enum.TagOrString, [| 'MIT, 'Apache2, 'MitOrApache2 |]],
    holder | String,
    year | String,
    spdx | default =
      license.id
      |> match {
        'MIT => "MIT",
        'Apache2 => "Apache-2.0",
        'MitOrApache2 => "MIT OR Apache-2.0",
      },

    outputs =
      let mit = (import "MIT.txt" as 'Template) { year = license.year, holder = license.holder } in
      let apache = (import "Apache-2.0.txt" as 'Template) { year = license.year, holder = license.holder } in
      license.id
      |> match {
        'MIT => { "LICENSE" | gens.Seed = mit },
        'Apache2 => { "LICENSE" | gens.Seed = apache },
        'MitOrApache2 => { "LICENSE-MIT" | gens.Seed = mit, "LICENSE-APACHE" | gens.Seed = apache },
      },
  },
}
