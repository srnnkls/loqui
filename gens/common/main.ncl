let gens = import gens in
{
  mise =
    gens.defaults (import "mise.toml")
    & {
      outputs | not_exported = { "mise.toml" = mise },
    },

  arbitre = {
    outputs
      | not_exported
      =
        if std.record.fields arbitre == ["outputs"] then
          {}
        else
          { ".github/arbitre.yaml" = arbitre },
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
          'MitOrApache2 notice =>
            {
              "LICENSE-MIT" | gens.Seed = mit notice,
              "LICENSE-APACHE" | gens.Seed = apache notice,
            },
          'Proprietary notice => { "LICENSE" | gens.Seed = proprietary notice },
        },
    },
}
& (import "../git/hk/main.ncl")
