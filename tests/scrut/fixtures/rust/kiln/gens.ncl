let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.rust
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  cargo.package.repository = "https://github.com/adavos/demo",
  cargo.crates = {
    kiln = {
      dependencies.kiln-fire = {},
      dev-dependencies.kiln-glaze = {},
    },
    kiln-fire.dependencies.kiln-glaze.features = ["oxide"],
    kiln-glaze = {},
  },
  cargo-deny.bans.deny.redb.wrappers = ["kiln-glaze"],
}
